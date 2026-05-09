// PM2 ecosystem config для Node.js приложений
// Замени плейсхолдеры:
//   {{APP_NAME}}   — comandos
//   {{APP_PATH}}   — /var/www/comandos.ai
//   {{ENTRY}}      — ./dist/server/entry.mjs (Astro), ./.output/server/index.mjs (Nuxt),
//                    ./server.js (Next custom), ./node_modules/.bin/next (Next),
//                    ./build/index.js (SvelteKit Node adapter), index.js (custom)
//   {{INSTANCES}}  — 2 (по числу vCPU обычно)
//   {{APP_PORT}}   — 3000

module.exports = {
  apps: [{
    name: '{{APP_NAME}}',
    script: '{{ENTRY}}',
    cwd: '{{APP_PATH}}',
    instances: {{INSTANCES}},
    exec_mode: 'cluster',
    // Node 20.6+ автоматически читает .env через --env-file
    node_args: '--env-file={{APP_PATH}}/.env',
    max_memory_restart: '700M',
    error_file: '/var/log/{{APP_NAME}}/err.log',
    out_file: '/var/log/{{APP_NAME}}/out.log',
    merge_logs: true,
    env: {
      NODE_ENV: 'production',
      HOST: '127.0.0.1',
      PORT: '{{APP_PORT}}'
    }
  }]
};
