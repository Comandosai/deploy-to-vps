#!/bin/bash
# static-stack.sh — установка стека для чисто статических сайтов
# Подходит для: HTML/CSS/JS, Hugo, Jekyll, готовый Astro/Vite билд (output: static)
#
# Что ставит:
#   - nginx + brotli + certbot
#   (никакого Node/PM2 — только nginx раздаёт файлы)

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_root
export DEBIAN_FRONTEND=noninteractive

step "[1/1] nginx + brotli + certbot"
apt_install nginx certbot python3-certbot-nginx \
  libnginx-mod-http-brotli-static libnginx-mod-http-brotli-filter
systemctl enable --now nginx >/dev/null 2>&1
systemctl is-active nginx && ok "nginx $(nginx -v 2>&1 | cut -d/ -f2)"

step "STATIC STACK READY"
echo "Next: upload your static files to /var/www/<project>/"
echo "Then: setup nginx vhost from templates/nginx-static.conf"
