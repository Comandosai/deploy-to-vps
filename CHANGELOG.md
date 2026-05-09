# Changelog

## v0.1.0 — 2026-05-09

Первая версия. Извлечена из реального опыта развёртывания comandos.ai на Beget VPS.

### Поддерживаемые стеки
- Astro (Node SSR/SSG)
- Next.js (standalone и обычный)
- Nuxt 3
- SvelteKit (Node adapter)
- Vite (статика)
- Express / Fastify / Koa (Node API)
- FastAPI / Flask / Django (Python)
- Go (компилируемые бинарники)
- Docker / Docker Compose
- Чистый HTML/CSS/JS

### Поддерживаемые VPS-провайдеры
- Beget (рекомендуемый)
- Timeweb
- REG.ru
- Selectel
- Любой другой с Ubuntu 22.04+ / 24.04

### Поддерживаемые DNS-регистраторы
- Beget
- REG.ru
- Namecheap
- GoDaddy
- RU-CENTER
- Yandex Cloud DNS
- Cloudflare (с предупреждением — заблокирован в РФ)

### Что навык делает
- Discovery: проект → VPS → домен → SSH-ключи → стек → GitHub
- Базовый hardening: swap, UFW, fail2ban, BBR, journald cap, unattended-upgrades
- Стек-специфичная установка: Node 22 + PM2 / Python + uv / Docker / nginx + brotli
- HTTPS через Let's Encrypt + auto-renew + HTTP→HTTPS redirect
- GitHub Actions для авто-деплоя на push в main
- Netdata мониторинг с basic auth через nginx
- Ежедневные бэкапы с retention 14 дней

### Известные ограничения
- Только Ubuntu/Debian (CentOS/RHEL не поддерживаются)
- Не настраивает off-site backup автоматически (даёт инструкции)
- Не покрывает email-сервер (SMTP/IMAP)
- Не настраивает БД отдельно (предполагается что БД у тебя на отдельном Supabase/managed PostgreSQL)
