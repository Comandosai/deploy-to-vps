Проверить что сайт работает и сервер в порядке.

1. Прочитай `<project>/docs/INFRA.md` чтобы узнать домен / IP.
2. Проверь HTTPS снаружи:
   ```bash
   curl -sI https://<domain>/ | head -5
   ```
   Должен быть `HTTP/2 200` + `strict-transport-security`.
3. Проверь редирект http→https:
   ```bash
   curl -sI http://<domain>/ | head -3
   ```
   Должен быть `301` на https.
4. Проверь срок SSL:
   ```bash
   ssh ... 'certbot certificates'
   ```
   Если осталось <30 дней и auto-renew не настроен — настрой `certbot renew --dry-run`.
5. Проверь что приложение слушает:
   ```bash
   ssh ... 'curl -sS http://127.0.0.1:<port>/ | head -1'
   ```
6. Проверь свободное место и логи:
   ```bash
   ssh ... 'df -h / && journalctl --disk-usage'
   ```
7. Сообщи результат:
   - ✅ Всё работает — короткая сводка
   - ❌ Что-то сломано — что именно + предложение фикса
