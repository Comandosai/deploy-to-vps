#!/bin/bash
# node-stack.sh — установка стека для Node.js приложений (SSR/SSG/API)
# Подходит для: Astro, Next.js, Nuxt, SvelteKit, Vite, Express, Fastify, etc.
#
# Что ставит:
#   - Node.js 22 LTS (NodeSource)
#   - PM2 (process manager + cluster mode)
#   - nginx + brotli модули + certbot
#   - PM2 systemd autostart

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_root
export DEBIAN_FRONTEND=noninteractive

step "[1/4] Node.js 22 LTS"
if ! command -v node >/dev/null || [ "$(node -v | cut -dv -f2 | cut -d. -f1)" -lt 22 ]; then
  apt-get remove -y -qq nodejs 2>&1 | tail -1 || true
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash - 2>&1 | tail -2
  apt_install nodejs
fi
ok "node $(node -v), npm $(npm -v)"

step "[2/4] nginx + brotli + certbot"
apt_install nginx certbot python3-certbot-nginx \
  libnginx-mod-http-brotli-static libnginx-mod-http-brotli-filter
systemctl enable --now nginx >/dev/null 2>&1
systemctl is-active nginx && ok "nginx $(nginx -v 2>&1 | cut -d/ -f2)"

step "[3/4] PM2 (cluster process manager)"
npm install -g pm2 2>&1 | tail -2
ok "pm2 $(pm2 -v)"

step "[4/4] PM2 systemd autostart"
env PATH=$PATH:/usr/bin pm2 startup systemd -u root --hp /root 2>&1 | tail -1
ok "PM2 will autostart on boot"

step "NODE STACK READY"
echo "Next: deploy your code to /var/www/<project>/"
echo "Then: cd /var/www/<project> && npm ci && npm run build"
echo "Then: pm2 start ecosystem.config.cjs && pm2 save"
