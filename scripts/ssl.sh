#!/bin/bash
# ssl.sh — выпуск Let's Encrypt сертификата + HTTP→HTTPS редирект
# Использование: ./ssl.sh <email> <domain> [www.domain ...]
# Пример:        ./ssl.sh user@example.com comandos.ai www.comandos.ai

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

require_root
require_command certbot
require_command nginx

EMAIL="${1:-}"
shift || true
DOMAINS=("$@")

if [ -z "$EMAIL" ] || [ ${#DOMAINS[@]} -eq 0 ]; then
  die "Usage: $0 <email> <domain> [extra-domains...]
Example: $0 user@example.com comandos.ai www.comandos.ai"
fi

# Build -d args for certbot
D_ARGS=()
for d in "${DOMAINS[@]}"; do
  D_ARGS+=(-d "$d")
done

step "Checking DNS resolution (with retry — DNS may be propagating)..."
SERVER_IP=$(curl -s4 https://api.ipify.org || true)
for d in "${DOMAINS[@]}"; do
  RESOLVED=""
  for attempt in $(seq 1 30); do
    R1=$(dig +short @1.1.1.1 "$d" A | head -1)
    R2=$(dig +short @8.8.8.8 "$d" A | head -1)
    if [ -n "$R1" ] && [ -n "$R2" ]; then
      if [ -n "$SERVER_IP" ] && [ "$R1" != "$SERVER_IP" ]; then
        echo "  [$attempt/30] $d → $R1 (cloudflare), $R2 (google) — пока не на этом сервере ($SERVER_IP), жду 60с..."
      else
        RESOLVED="$R1"
        break
      fi
    else
      echo "  [$attempt/30] $d ещё не резолвится, жду 60с..."
    fi
    sleep 60
  done
  if [ -z "$RESOLVED" ]; then
    die "$d не резолвится после 30 минут. Проверь DNS-записи у регистратора (см. docs/providers-dns.md)."
  fi
  echo "  ✅ $d → $RESOLVED"
done

step "Issuing Let's Encrypt certificate..."
certbot --nginx \
  "${D_ARGS[@]}" \
  --non-interactive --agree-tos \
  -m "$EMAIL" \
  --redirect 2>&1 | tail -15

step "Verifying..."
certbot certificates 2>&1 | grep -E "Domains|Expiry" | head -4

# Test HTTPS works
PRIMARY_DOMAIN="${DOMAINS[0]}"
sleep 2
HTTP_CODE=$(curl -sS -o /dev/null -w "%{http_code}" "https://$PRIMARY_DOMAIN/")
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "301" ] || [ "$HTTP_CODE" = "302" ]; then
  ok "https://$PRIMARY_DOMAIN/ → HTTP $HTTP_CODE"
else
  warn "https://$PRIMARY_DOMAIN/ returned HTTP $HTTP_CODE — investigate"
fi

step "SSL READY"
echo "Auto-renew: enabled via certbot.timer (systemctl list-timers certbot*)"
echo "Cert path:  /etc/letsencrypt/live/$PRIMARY_DOMAIN/"
echo "Renewal:    certbot will auto-renew 30 days before expiry"
