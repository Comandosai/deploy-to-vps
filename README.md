# deploy-to-vps

> 📦 **УПАКОВАНО · ПРОВЕРЕНО · ОПУБЛИКОВАНО**
> ✅ Claude Code  ✅ OpenAI Codex  ✅ Google Antigravity
> 🔗 https://github.com/Comandosai/deploy-to-vps

Навык, который **разворачивает любой веб-проект на VPS-сервер за один разговор**. Никаких знаний DevOps не нужно — AI-агент ведёт за руку. Работает в Claude Code, OpenAI Codex и Google Antigravity.

## Что умеет

- 🛒 **Помогает выбрать VPS** если у тебя его ещё нет (Beget, Timeweb, REG.ru, Selectel)
- 🔐 **Настраивает SSH** автоматически (ключи, парольный доступ → ключ)
- 🛡 **Базовая защита**: firewall, fail2ban, BBR, auto security upgrades
- 🚀 **Любой стек**: Astro / Next.js / Nuxt / SvelteKit / Vite / static HTML / Node.js API / Python (FastAPI/Flask/Django) / Docker
- 🌐 **Подключает домен** — даёт точные DNS-инструкции под твоего регистратора
- 🔒 **HTTPS бесплатно** через Let's Encrypt + auto-renew
- 🔄 **Авто-деплой** через GitHub Actions — `git push` → сайт обновляется за 50 секунд
- 📊 **Мониторинг** Netdata — графики CPU/RAM/диска в браузере
- 💾 **Ежедневные бэкапы** настроек и сертификатов

## 🇷🇺 Russia-friendly

- ❌ Не Vercel (заблокирован)
- ❌ Не Cloudflare (заблокирован)
- ✅ Beget, Timeweb, REG.ru, Selectel, Yandex Cloud — все работают
- ✅ Поддержка российских регистраторов и платёжных методов

## Как установить

### Шаг 0 — установи Claude Code (если ещё нет)

Нужны Node.js (v18+) и сам CLI:
```bash
# macOS / Linux
brew install node           # или скачай с https://nodejs.org
npm install -g @anthropic-ai/claude-code

# Windows — скачай Node с https://nodejs.org, потом в PowerShell:
npm install -g @anthropic-ai/claude-code
```
Проверка: `claude --version`

### Шаг 1 — клонируй этот репозиторий

```bash
git clone https://github.com/Comandosai/deploy-to-vps.git
```
Получится папка `deploy-to-vps/` (имя совпадает с `name` в `SKILL.md` — это важно).

### Шаг 2 — выбери способ установки

#### Вариант A — глобально (доступен во всех проектах)

```bash
mkdir -p ~/.claude/skills
cp -r deploy-to-vps ~/.claude/skills/
```

> **Важно**: имя папки в `~/.claude/skills/` должно быть ровно `deploy-to-vps` (как в `name:` SKILL.md). Если ты переименовал клонированную папку — переименуй обратно.

#### Вариант B — для конкретного проекта

```bash
cd /путь/к/твоему/проекту
mkdir -p .claude/skills
cp -r /путь/к/клонированному/deploy-to-vps .claude/skills/
```

#### Вариант C — открыть Kit как проект (без установки skill)

Просто открой папку `deploy-to-vps/` в Claude Code:
```bash
cd deploy-to-vps && claude
```
Claude прочитает `CLAUDE.md` и сразу будет знать что делать. Удобно если тестируешь.

### Проверка что работает

Запусти `claude` в любой папке и напиши: `/skills`. В списке должен появиться `deploy-to-vps`.

## Как использовать

Открой Claude Code в папке своего проекта (или пустой папке если проекта нет) и напиши **что-нибудь из этого**:

- "хочу залить свой сайт на сервер"
- "разверни мой проект на VPS"
- "переехать с Tilda/Vercel на свой сервер"
- "deploy this project to a server"
- "опубликуй сайт"
- "помоги выбрать хостинг для проекта"

Claude автоматически активирует навык, начнёт задавать вопросы и проведёт через все шаги.

## Что понадобится

- **Минимум**: ничего, Claude поможет всё купить и настроить
- **Желательно**: проект на GitHub (для авто-деплоя), доменное имя

## Сколько времени занимает

| Сценарий | Примерное время |
|---|---|
| Уже есть VPS, домен, GitHub-репо | 30 минут |
| Нет VPS — купить + развернуть | 60 минут |
| Нет ничего — выбрать всё с нуля | 90 минут |

## Безопасность

- Все пароли и ключи Claude кладёт в `<твой_проект>/.claude/credentials.md` — этот файл **в `.gitignore`**, не попадает в репозиторий
- SSH-ключ для авто-деплоя имеет **forced-command** — даже если утечёт, кроме как `deploy.sh` ничего не запустит
- Парольный SSH **отключается после установки ключей**
- Все секреты GitHub Actions — в Repository Secrets (зашифрованы Github)

## Что ты получишь в итоге

Полностью production-ready сервер:

- HTTPS с авто-обновлением сертификата
- HTTP/2 + Brotli compression (сайт грузится быстро)
- Security headers (HSTS, X-Frame-Options, Permissions-Policy)
- TCP BBR (быстрее по нестабильным сетям)
- Авто-обновление security патчей Ubuntu
- PM2 cluster mode (использует все ядра, перезапускается при крэшах)
- Nginx с правильным кешем и сжатием
- Netdata дашборд мониторинга
- Ежедневные бэкапы критичных файлов
- GitHub Actions auto-deploy
- Логи через journald с лимитом 1GB
- Docs `INFRA.md` в твоём проекте — что где лежит на сервере

## Поддержка / вопросы

Этот навык создан в рамках COMANDOS AI — https://comandos.ai

Telegram: @ai_comandos

## Лицензия

Free для использования в любых проектах. Атрибуция приветствуется.
