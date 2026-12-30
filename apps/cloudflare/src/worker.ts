import app from '../../web/.svelte-kit/cloudflare/_worker.js';

interface Env {
  ASSETS: Fetcher;
}

export default {
  fetch(request: Request, env: Env, context: ExecutionContext): Promise<Response> {
    return app.fetch(request, env, context);
  }
};
