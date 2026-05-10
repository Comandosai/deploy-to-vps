# deploy-to-vps

> 📦 **УПАКОВАНО · ПРОВЕРЕНО · ОПУБЛИКОВАНО**
> ✅ Claude Code  ✅ OpenAI Codex  ✅ Google Antigravity
> 🔗 https://github.com/Comandosai/deploy-to-vps

Навык для развёртывания любого веб-проекта на VPS с production-стеком (nginx + HTTPS + auto-deploy + мониторинг + бэкапы). Russia-friendly: рекомендует Beget / Timeweb / REG.ru / Selectel.

## Правила

- Общайся с пользователем **на русском**
- Пользователь нетехнический — объясняй просто, без жаргона
- **Один шаг — один вопрос** (не 5 пунктов сразу)
- Все секреты (SSH-ключи, пароли, .env) → в `<project>/.claude/credentials.md`, никогда в git
- Все скрипты в `scripts/`, конфиги в `templates/`, документация в `docs/`
- Полный сценарий — в `.agents/skills/deploy-to-vps/SKILL.md` (10 фаз)

## Триггерные фразы

«разверни на сервер» / «залить на VPS» / «опубликуй сайт» / «deploy» / «переехать с Vercel» / «купить VPS» / «нужен хостинг» / «настрой сервер»

## Когда пользователь говорит «разверни мой проект»

Открой `.agents/skills/deploy-to-vps/SKILL.md` и иди по фазам:

1. **Discovery** — узнай: код есть? VPS есть? домен? GitHub?
2. **SSH** — настрой ключ (сценарии A/B/C/D в SKILL.md)
3. **Hardening** — на сервере: `bash scripts/base-hardening.sh` (всегда первым)
4. **Stack** — определи стек по файлам:
   - `package.json` → `scripts/node-stack.sh`
   - `requirements.txt` / `pyproject.toml` → `scripts/python-stack.sh`
   - `Dockerfile` → `scripts/docker-stack.sh`
   - только HTML → `scripts/static-stack.sh`
5. **Deploy** — клонируй репо (deploy-key для приватных), `npm ci && npm run build` или аналог
6. **nginx** — шаблон из `templates/nginx-{stack}.conf`, заменить `{{DOMAIN}}` / `{{PORT}}`, `nginx -t && systemctl reload nginx`
7. **SSL** — `certbot --nginx -d <domain> -d www.<domain> --non-interactive --agree-tos -m <email> --redirect`
8. **Auto-deploy** — `templates/github-actions.yml` + SSH-ключ с forced-command
9. **Monitoring** — `bash scripts/monitoring.sh` (Netdata + nginx basic auth)
10. **Backups** — `bash scripts/backup.sh <project>` (ежедневно, 14 дней retention)
11. **Summary** — итоговый отчёт + запись в `<project>/docs/INFRA.md`

## Безопасность

- Сгенерируй `.claude/credentials.md` если нет, добавь `.claude/` в `.gitignore`
- Если пользователь прислал пароль в чате → предупреди, после развёртки `passwd root` или отключи `PasswordAuthentication`
- Deploy-key — read-only
- GitHub Actions SSH-ключ — с `command="/opt/<project>/deploy.sh",no-port-forwarding,no-X11-forwarding`

## Ошибки

- `nginx -t` fails → проверь `nginx -v` и удалить дубли директив (часто конфликт с certbot snippet)
- `certbot unauthorized` → DNS не пропагнулся, `dig +short @1.1.1.1 <domain>` каждые 5 мин
- Build OOM → swap 8 GB или сборка локально + `scp dist/`
- `connection refused` на 80/443 → `ufw status`, `ufw allow 80/tcp && ufw allow 443/tcp`
- Полный список → `docs/troubleshooting.md`

## Когда показать статус существующего сервера

Если в проекте есть `docs/INFRA.md` — прочитай и покажи сводку (IP, домен, стек, когда последний деплой, ссылки на мониторинг). Если файла нет — спроси IP и подключись по SSH.

## Стиль

Терсе. Без воды. Не молчи во время длинных команд — пиши «выполняю base-hardening, ~2 мин».
