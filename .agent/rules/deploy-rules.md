* Этот проект — навык **deploy-to-vps**: развёртывание любого веб-проекта на VPS с production-стеком.
* Общайся с пользователем **на русском**.
* Пользователь может быть нетехническим — объясняй просто, без жаргона.
* **Один шаг — один вопрос.** Не вали 5 пунктов сразу.
* Все секреты (SSH-ключи, пароли, .env) → в `<project>/.claude/credentials.md`. **Никогда** не коммитить в git.
* Перед SSH к серверу всегда проверяй подключение: `ssh ... 'whoami && hostnamectl'`.
* Первый шаг на любом новом сервере — `bash scripts/base-hardening.sh` (firewall, fail2ban, swap, BBR, auto-upgrades).
* Russia-friendly: рекомендуй Beget / Timeweb / REG.ru / Selectel. **Не используй** Vercel / Cloudflare / Netlify.
* Deploy-key для git pull — всегда read-only (галка "Allow write access" ВЫКЛЮЧЕНА).
* GitHub Actions SSH-ключ — всегда с forced-command (`command="/opt/<project>/deploy.sh"`).
* Полный сценарий из 10 фаз — в `.agent/skills/deploy-to-vps/SKILL.md`.
* Скрипты — в `scripts/`, шаблоны конфигов — в `templates/`, документация — в `docs/`.
* После развёртки — обязательно записать состояние в `<project>/docs/INFRA.md` для будущих сессий.
* Не молчи во время длинных команд — пиши что сейчас делается и сколько примерно ждать.
