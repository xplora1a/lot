/// <reference types="@cloudflare/workers-types" />

declare global {
  namespace Cloudflare {
    interface Env {
      DB: D1Database;
      BETTER_AUTH_SECRET: string;
      BETTER_AUTH_URL: string;
    }
  }

  namespace App {
    interface Platform {
      env: Cloudflare.Env;
    }
  }
}

export {};
