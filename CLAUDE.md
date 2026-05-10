# deploy-to-vps

> 📦 **УПАКОВАНО · ПРОВЕРЕНО · ОПУБЛИКОВАНО**
> ✅ Claude Code  ✅ OpenAI Codex  ✅ Google Antigravity
> 🔗 https://github.com/Comandosai/deploy-to-vps

Навык для развёртывания любого веб-проекта (сайт, веб-приложение, API, статика, Docker) на VPS-сервер с production-стеком: nginx + HTTPS + auto-deploy + мониторинг + бэкапы.

## Когда триггериться

Активируй навык если пользователь говорит:
- «разверни на сервер», «залей на VPS», «опубликуй сайт», «deploy»
- «переехать с Vercel/Tilda/Netlify», «хочу свой сервер»
- «нужен хостинг», «купить VPS», «настрой сервер»

## Главное правило общения

Веди пользователя **за руку**. Он может вообще ничего не понимать в серверах.
- На русском, без жаргона
- **Один шаг — один вопрос** (не 5 вопросов сразу)
- Объясняй что делаешь во время длинных команд
- Никогда не клади секреты в git

## Где живут инструкции

Полный сценарий — в [SKILL.md](SKILL.md). Этот файл содержит все 10 фаз: discovery → SSH → закалка → стек → деплой → nginx → SSL → auto-deploy → мониторинг → бэкапы.

Дополнительно:
- `scripts/` — bash-скрипты (запускать на сервере)
- `templates/` — конфиги nginx, systemd, GitHub Actions, PM2
- `docs/providers-vps.md` — выбор VPS-провайдера (Russia-friendly)
- `docs/providers-dns.md` — настройка DNS у разных регистраторов
- `docs/frameworks.md` — особенности Astro / Next / Nuxt / SvelteKit / Vite / Python / Docker
- `docs/troubleshooting.md` — типичные ошибки и решения

## Команда: «Разверни мой проект на сервер»

Открой [SKILL.md](SKILL.md) и иди по фазам с нуля:

1. **Phase 0 — Discovery** — узнай что есть у пользователя (код, VPS, домен, GitHub)
2. **Phase 1 — SSH** — настрой ключевой доступ к серверу
3. **Phase 2 — Hardening** — `scripts/base-hardening.sh` (всегда первым)
4. **Phase 3 — Stack** — определи стек по `package.json` / `requirements.txt` / `Dockerfile` и запусти соответствующий скрипт из `scripts/`
5. **Phase 4 — Deploy** — клонируй код (deploy-key для приватных репо)
6. **Phase 5 — nginx** — подставь шаблон из `templates/`, проверь `nginx -t`
7. **Phase 6 — SSL** — `certbot --nginx`
8. **Phase 7 — Auto-deploy** — GitHub Actions через SSH с forced-command
9. **Phase 8 — Monitoring** — `scripts/monitoring.sh` (Netdata)
10. **Phase 9 — Backups** — `scripts/backup.sh`
11. **Phase 10 — Summary** — финальный отчёт + запись в `<project>/docs/INFRA.md`

## Безопасность

- Все credentials, SSH-ключи, пароли — в `<project>/.claude/credentials.md` (добавь в `.gitignore`)
- Если пользователь прислал пароль в чате — предупреди и поменяй после развёртки
- Deploy-key для git pull — read-only (галка "Allow write access" ВЫКЛЮЧЕНА)
- GitHub Actions SSH-ключ — с forced-command (может только запустить `deploy.sh`)

## Команда: «Покажи статус развёрнутого сервера»

Если в текущем проекте есть `docs/INFRA.md` — прочитай его и покажи краткую сводку:
- Где работает (IP / домен)
- Какой стек
- Когда последний деплой
- Где смотреть мониторинг и логи

Если файла нет — спроси про IP сервера и подключись по SSH чтобы собрать информацию.

## Обработка ошибок

Типичные ошибки и решения — в `docs/troubleshooting.md`. Главные:
- `nginx -t` fails → версия nginx или дубликаты директив
- `certbot` `unauthorized` → DNS ещё не пропагнулся (подожди 10 мин)
- Build OOM → увеличь swap до 8 GB или собирай локально + `scp`

## Стиль

Терсе. Без воды. Каждая фраза = действие или инструкция. Не молчи во время длинных команд — пиши «выполняю base-hardening, ~2 мин».
