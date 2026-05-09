#!/bin/bash
# Server-side deploy script — запускается через GitHub Actions SSH
# Положить в /opt/{{APP_NAME}}/deploy.sh
# Forced-command в /root/.ssh/authorized_keys для restricted SSH ключа:
#   command="/opt/{{APP_NAME}}/deploy.sh",no-port-forwarding,no-X11-forwarding,no-pty ssh-ed25519 AAAA...
#
# Замени плейсхолдеры:
#   {{APP_NAME}}     — comandos
#   {{APP_PATH}}     — /var/www/comandos.ai
#   {{BUILD_CMD}}    — npm run build (Node) | python -m build (Python) | docker compose build (Docker) | empty (static)
#   {{INSTALL_CMD}}  — npm ci (Node) | .venv/bin/pip install -r requirements.txt (Python) | empty (Docker/static)
#   {{RELOAD_CMD}}   — pm2 reload {{APP_NAME}} --update-env  (Node)
#                      systemctl restart {{APP_NAME}}.service (Python/Go via systemd)
#                      docker compose up -d --build           (Docker)
#                      true                                    (static)
#   {{HEALTH_PORT}}  — 3000 (Node) | 8000 (Python) | 8080 (Docker) | пусто (static — проверять через nginx)

set -e
APP={{APP_PATH}}
LOG=/var/log/{{APP_NAME}}/deploy.log

exec > >(tee -a "$LOG") 2>&1
echo ""
echo "===== DEPLOY $(date -u +%FT%TZ) ====="

cd "$APP"

echo "[1/5] git pull"
git pull --ff-only

echo "[2/5] install dependencies"
{{INSTALL_CMD}}

echo "[3/5] build"
{{BUILD_CMD}}

echo "[4/5] reload application"
{{RELOAD_CMD}}

echo "[5/5] smoke test"
sleep 2
HTTP=$(curl -sS -o /dev/null -w "%{http_code}" http://127.0.0.1:{{HEALTH_PORT}}/ || echo "ERR")
echo "smoke /: HTTP $HTTP"
if [ "$HTTP" != "200" ] && [ "$HTTP" != "301" ] && [ "$HTTP" != "302" ]; then
  echo "DEPLOY FAILED — HTTP $HTTP"
  exit 1
fi
echo "===== DONE ====="
