#!/bin/bash
# docker-stack.sh — установка Docker для контейнеризованных приложений
# Подходит для: любые Dockerfile + docker-compose.yml проекты
#
# Что ставит:
#   - Docker Engine (последний stable)
#   - Docker Compose plugin
#   - nginx (для reverse-proxy наружу) + brotli + certbot

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_root
export DEBIAN_FRONTEND=noninteractive

step "[1/3] Docker Engine + Compose plugin"
if ! command -v docker >/dev/null; then
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc

  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
    > /etc/apt/sources.list.d/docker.list

  apt-get update -qq
  apt_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  systemctl enable --now docker >/dev/null 2>&1
fi
ok "docker $(docker --version | cut -d' ' -f3 | tr -d ',')"
ok "compose $(docker compose version --short 2>/dev/null || echo unknown)"

step "[2/3] nginx (reverse-proxy для контейнеров) + certbot"
apt_install nginx certbot python3-certbot-nginx \
  libnginx-mod-http-brotli-static libnginx-mod-http-brotli-filter
systemctl enable --now nginx >/dev/null 2>&1
ok "nginx $(nginx -v 2>&1 | cut -d/ -f2)"

step "[3/3] Docker Compose autostart on boot"
# Docker сам поднимет контейнеры с restart: unless-stopped
# Дополнительно: можно настроить systemd unit для конкретного compose-проекта
ok "Docker daemon enabled — containers with 'restart: unless-stopped' will autostart"

step "DOCKER STACK READY"
echo "Next steps:"
echo "  1. Clone your repo to /var/www/<project>/"
echo "  2. cd /var/www/<project> && docker compose up -d"
echo "  3. Setup nginx vhost from templates/nginx-docker.conf"
echo "     (proxy_pass to your container's exposed port, e.g. 127.0.0.1:8080)"
