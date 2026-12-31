import { building } from '$app/environment';
import { svelteKitHandler } from 'better-auth/svelte-kit';
import type { Handle } from '@sveltejs/kit';
import { getAuth } from '$lib/server/auth';

const localHosts = new Set(['localhost', '127.0.0.1']);

export const handle: Handle = async ({ event, resolve }) => {
  const isLocal = localHosts.has(event.url.hostname);
  const env = event.platform?.env;
  const isAuthRequest = event.url.pathname.startsWith('/api/auth');

  if (
    isAuthRequest &&
    (!env?.DB ||
      !env.EMAIL ||
      !env.EMAIL_FROM ||
      !env.BETTER_AUTH_SECRET ||
      (!isLocal && !env.BETTER_AUTH_URL))
  ) {
    return new Response('Authentication is not configured.', { status: 503 });
  }

  if (!env?.DB || !env.BETTER_AUTH_SECRET || (!isLocal && !env.BETTER_AUTH_URL)) {
    return resolve(event);
  }

  return svelteKitHandler({ event, resolve, auth: getAuth(env), building });
};
