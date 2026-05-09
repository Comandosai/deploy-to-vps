Развернуть текущий проект на VPS-сервер с production-стеком.

Это полный сценарий «с нуля до работающего сайта на HTTPS».

1. Открой `.agent/skills/deploy-to-vps/SKILL.md` и работай по нему фаза за фазой.
2. Phase 0 (Discovery): задавай вопросы по одному — код, VPS, домен, GitHub.
3. Phase 1-9: SSH → hardening → стек → код → nginx → SSL → auto-deploy → мониторинг → бэкапы.
4. Используй скрипты из `scripts/` и шаблоны из `templates/`. Не выдумывай команды — всё уже готово.
5. Все секреты (SSH-ключи, .env, пароли) → в `<project>/.claude/credentials.md`. Добавь `.claude/` в `.gitignore` если нет.
6. После Phase 9 — покажи финальный отчёт (Phase 10) и запиши состояние сервера в `<project>/docs/INFRA.md`.
7. Сообщи: «Готово. Сайт работает. Состояние сохранено в docs/INFRA.md, секреты в .claude/credentials.md.»
