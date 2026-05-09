#!/bin/bash
# monitoring.sh — установка Netdata + nginx reverse-proxy с basic auth
# Запускается ПОСЛЕ установки nginx (любой *-stack.sh)
#
# Доступ: https://<domain>/netdata/  user: metrics  password: (генерируется)
# Пароль сохраняется в /root/.netdata-credentials

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_root
require_command nginx

step "[1/3] Install Netdata"
if ! systemctl is-active netdata >/dev/null 2>&1; then
  wget -qO /tmp/netdata-kickstart.sh https://get.netdata.cloud/kickstart.sh
  sh /tmp/netdata-kickstart.sh --dont-wait --disable-telemetry --stable-channel --non-interactive 2>&1 | tail -5
  rm -f /tmp/netdata-kickstart.sh
fi
systemctl is-active netdata && ok "netdata active"

step "[2/3] Bind Netdata to localhost only"
NDC=/etc/netdata/netdata.conf
if [ -f "$NDC" ]; then
  if grep -q "^\s*bind to" "$NDC"; then
    sed -i 's|^\s*#*\s*bind to.*|    bind to = 127.0.0.1:19999|' "$NDC"
  elif grep -q "^\[web\]" "$NDC"; then
    sed -i '/^\[web\]/a\    bind to = 127.0.0.1:19999' "$NDC"
  else
    printf "\n[web]\n    bind to = 127.0.0.1:19999\n" >> "$NDC"
  fi
fi
systemctl restart netdata
sleep 3
ok "netdata bound to 127.0.0.1:19999"

step "[3/3] nginx basic auth + credentials"
NETDATA_PASS=$(openssl rand -base64 18)
echo "metrics:$(openssl passwd -apr1 "$NETDATA_PASS")" > /etc/nginx/.netdata-auth
chmod 640 /etc/nginx/.netdata-auth
chown root:www-data /etc/nginx/.netdata-auth

cat > /root/.netdata-credentials <<EOF
URL:      https://<your-domain>/netdata/
User:     metrics
Password: $NETDATA_PASS
EOF
chmod 600 /root/.netdata-credentials

ok "Netdata credentials saved to /root/.netdata-credentials"
echo ""
echo "================================================================"
echo "ADD THIS TO YOUR NGINX VHOST INSIDE 'server {' BLOCK:"
echo "================================================================"
cat <<'EOF'

    location /netdata/ {
        auth_basic "Monitoring";
        auth_basic_user_file /etc/nginx/.netdata-auth;

        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Forwarded-Server $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_pass http://127.0.0.1:19999/;
        proxy_http_version 1.1;
        proxy_pass_request_headers on;
        proxy_set_header Connection "keep-alive";
        proxy_buffering off;
        gzip on;
        gzip_proxied any;
        gzip_types *;
    }
EOF
echo "================================================================"
echo ""
echo "Then: nginx -t && systemctl reload nginx"
echo "Access at: https://<your-domain>/netdata/"
echo "Credentials: cat /root/.netdata-credentials"
