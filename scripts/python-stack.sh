#!/bin/bash
# python-stack.sh — установка стека для Python приложений
# Подходит для: FastAPI, Flask, Django, Starlette, Quart
#
# Что ставит:
#   - Python 3 + venv + pip
#   - uv (быстрый менеджер пакетов, опционально)
#   - nginx + brotli + certbot
#   - systemd для запуска приложения как сервис

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_root
export DEBIAN_FRONTEND=noninteractive

step "[1/3] Python 3 + venv + pip"
apt_install python3 python3-venv python3-pip python3-dev libpq-dev
ok "python $(python3 --version | cut -d' ' -f2)"

step "[2/3] uv (modern Python package manager — optional)"
if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh 2>&1 | tail -2
  # Make uv available system-wide
  ln -sf /root/.local/bin/uv /usr/local/bin/uv 2>/dev/null || true
fi
command -v uv >/dev/null && ok "uv $(uv --version | cut -d' ' -f2)" || warn "uv not installed (optional)"

step "[3/3] nginx + brotli + certbot"
apt_install nginx certbot python3-certbot-nginx \
  libnginx-mod-http-brotli-static libnginx-mod-http-brotli-filter
systemctl enable --now nginx >/dev/null 2>&1
ok "nginx $(nginx -v 2>&1 | cut -d/ -f2)"

step "PYTHON STACK READY"
echo "Next steps for your Python app:"
echo "  1. Deploy code to /var/www/<project>/"
echo "  2. cd /var/www/<project> && python3 -m venv .venv"
echo "  3. .venv/bin/pip install -r requirements.txt"
echo "  4. Setup systemd unit from templates/systemd-app.service"
echo "  5. Setup nginx vhost from templates/nginx-python.conf"
