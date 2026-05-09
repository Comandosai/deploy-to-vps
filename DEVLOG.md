# DEVLOG — журнал разработки навыка

Хронологический лог изменений. Каждая сессия AI-агента над навыком должна писать сюда краткую сводку.

---

## 2026-05-09 — фиксы по результатам аудита

После прогона двух аудиторов (skill-структура + user journey «Маша-маркетолог»):
- Заменён реальный IP `155.212.142.198` (принадлежит реальному хосту) → документационный `203.0.113.45` (TEST-NET-3, RFC 5737) в 4 файлах: `docs/providers-dns.md`, `docs/providers-vps.md`, `templates/nginx-node-ssr.conf`, `templates/github-actions.yml`
- `SKILL.md` Phase 1: убран `sshpass` (нет в core homebrew на macOS), заменён на интерактивный `ssh-copy-id`. Запрет вставлять пароль в команду.
- `SKILL.md` Phase 1 Сценарий C: добавлен успокаивающий текст про пароль в чате + явное отключение `PasswordAuthentication`.
- `SKILL.md` Phase 4: добавлены инструкции по созданию GitHub-репо (через `gh` CLI или вручную) и rsync-вариант с примером команды.
- `SKILL.md` Phase 6: вместо одной проверки DNS — retry-loop 30×60с с проверкой по двум резолверам.
- `SKILL.md` Phase 7: успокаивающий текст перед показом приватного ключа (объяснение forced-command).
- `SKILL.md` Phase 10: явная команда «открой URL в браузере» + ожидание подтверждения.
- `scripts/base-hardening.sh`: убран `ufw --force reset` (был не идемпотентен — стирал пользовательские правила).
- `scripts/ssl.sh`: добавлен retry-loop ожидания DNS вместо немедленного `die`. Сравнение с фактическим IP сервера.
- `README.md`: добавлен Шаг 0 (Node.js + Claude Code), Шаг 1 (clone), уточнено имя папки `deploy-to-vps` для skill loader.
- `INSTALL.md`: добавлен Шаг 0 (установка Claude Code) и инструкция переименования папки.
- `ИНСТРУКЦИЯ.md`: уточнено что slash-команды работают только в Antigravity.
- `docs/troubleshooting.md`: добавлены разделы «Провайдер / биллинг» (Beget 2FA, сброс root-пароля у каждого провайдера, продление домена) и «Сайт открывается, но...» (403, 502, mixed content, истёкший SSL).
- Удалён `.planning/HANDOFF.json` (внутренний артефакт).
- Все три копии `SKILL.md` (root, `.agent/skills/`, `.agents/skills/`) пересинхронизированы.

## 2026-05-09 — мульти-платформенная упаковка

- Переименовано: `deploy-to-vps/` → `Deploy-to-VPS-Kit/`
- Добавлен мульти-платформенный пакет:
  - `CLAUDE.md` — entry для Claude Code
  - `AGENTS.md` — entry для OpenAI Codex
  - `.agent/rules/deploy-rules.md` — правила (всегда в контексте Antigravity)
  - `.agent/skills/deploy-to-vps/SKILL.md` — копия основного скилла
  - `.agent/workflows/{start,deploy,check,server-status}.md` — slash-команды Antigravity
  - `.agents/skills/deploy-to-vps/SKILL.md` — копия для Codex
- Создана `ИНСТРУКЦИЯ.md` для нетехнического пользователя
- Добавлены `STATUS.md`, `DEVLOG.md`, `.gitignore`

## 2026-05-09 — первая версия скилла

- 10-фазный сценарий развёртки в `SKILL.md`
- Скрипты под 4 стека: Node, Python, Docker, static
- Шаблоны nginx / PM2 / systemd / GitHub Actions
- Документация: VPS-провайдеры, DNS-регистраторы, frameworks, troubleshooting
- Russia-friendly: Beget / Timeweb / REG.ru / Selectel (без Vercel/Cloudflare)
