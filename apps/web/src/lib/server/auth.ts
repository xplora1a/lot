import { betterAuth } from 'better-auth';

const localOrigins = [
  'http://localhost:5173',
  'http://127.0.0.1:5173',
  'http://localhost:8787',
  'http://127.0.0.1:8787'
];

function createAuth(env: Cloudflare.Env) {
  const baseURL = env.BETTER_AUTH_URL || 'http://localhost:8787';
  const isLocalBaseURL = ['localhost', '127.0.0.1'].includes(new URL(baseURL).hostname);
  const auth = betterAuth({
    appName: 'Library of Things',
    database: env.DB,
    secret: env.BETTER_AUTH_SECRET,
    baseURL,
    trustedOrigins: isLocalBaseURL ? [baseURL, ...localOrigins] : [baseURL],
    experimental: {
      instrumentation: {
        enabled: false
      }
    },
    emailAndPassword: {
      enabled: true,
      requireEmailVerification: true
    },
    emailVerification: {
      sendOnSignUp: true,
      sendVerificationEmail: async ({ user, url }) => {
        await env.EMAIL.send({
          from: env.EMAIL_FROM,
          to: user.email,
          subject: 'Verify your Library of Things account',
          text: `Please confirm your email address by opening this link:\n\n${url}`
        });
      }
    }
  });

  return auth;
}

type AuthInstance = ReturnType<typeof createAuth>;
const authInstances = new WeakMap<Cloudflare.Env['DB'], AuthInstance>();

export function getAuth(env: Cloudflare.Env): AuthInstance {
  const cached = authInstances.get(env.DB);
  if (cached) return cached;

  const auth = createAuth(env);
  authInstances.set(env.DB, auth);
  return auth;
}
