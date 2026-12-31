import app from '../../web/.svelte-kit/cloudflare/_worker.js';

interface Env {
  ASSETS: Fetcher;
  DB: D1Database;
  EMAIL: SendEmail;
  EMAIL_FROM: string;
  BETTER_AUTH_SECRET: string;
  BETTER_AUTH_URL: string;
}

export default {
  fetch(request: Request, env: Env, context: ExecutionContext): Promise<Response> {
    return app.fetch(request, env, context);
  }
};
