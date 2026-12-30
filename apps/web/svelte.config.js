import adapter from '@sveltejs/adapter-cloudflare';
import { vitePreprocess } from '@sveltejs/vite-plugin-svelte';

const config = {
  preprocess: vitePreprocess(),
  kit: {
    adapter: adapter({
      config: 'wrangler.adapter.jsonc',
      platformProxy: {
        configPath: '../cloudflare/wrangler.jsonc',
        persist: true,
        envFiles: ['.dev.vars']
      }
    })
  }
};

export default config;
