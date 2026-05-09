Показать текущее состояние развёрнутого сервера.

1. Прочитай `<project>/docs/INFRA.md` — там должна быть полная картина (IP, домен, стек, последний деплой, ссылки).
2. Если файла нет — спроси у пользователя IP сервера и путь к SSH-ключу.
3. Подключись по SSH и собери информацию:
   - `uptime` — нагрузка
   - `df -h /` — свободно на диске
   - `free -h` — память
   - `systemctl status nginx` — статус веб-сервера
   - Для Node: `pm2 list`
   - Для Python: `systemctl status <project>.service`
   - Для Docker: `docker compose ps`
   - `certbot certificates` — срок действия SSL
   - `ls -lh /var/backups/<project>/ | tail -3` — последние бэкапы
4. Покажи краткую сводку:
   ```
   Сервер: <IP> / https://<domain>
   Uptime: X дней | CPU/RAM: X% / X%
   Диск: X / Y GB занято
   Nginx: ✅ running
   App: ✅ running (PID/PM2/Docker)
   SSL: до <date>
   Последний бэкап: <date>
   ```
5. Если что-то не ОК — подсвети красным и предложи фикс.
