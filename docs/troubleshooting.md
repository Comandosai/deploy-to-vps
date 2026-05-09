# Troubleshooting — что делать когда что-то сломалось

## SSH-проблемы

### `Permission denied (publickey)`
- SSH-ключ не загружен на сервер
- Решение: `ssh-copy-id -i ~/.ssh/<key>.pub root@<IP>` (потребует пароль один раз)

### `Connection refused`
- SSH-демон не запущен ИЛИ порт 22 закрыт в firewall
- Сначала проверь файрвол провайдера (некоторые блокируют до настройки UFW)
- Через консоль провайдера: `systemctl status ssh && ufw status`

### `Connection timed out`
- IP неправильный, или сервер не запущен
- Проверь в кабинете провайдера что сервер `running`

### `Host key verification failed`
- IP реюзнули, ключ старый
- `ssh-keygen -R <IP>` и подключайся заново

---

## DNS / SSL

### `dig` возвращает старый IP
- Кеш DNS-провайдера. Подожди ещё 5-15 мин.
- Используй `+nocache`: `dig +nocache @1.1.1.1 yourdomain.com A`

### `certbot fail: unauthorized`
- DNS ещё не пропагнулся, certbot не смог достучаться
- Подожди 10 мин, повтори

### `certbot fail: too many failed authorizations`
- Лимит Let's Encrypt: 5 неудачных попыток в час
- Жди час, потом пробуй

### `certbot fail: connection refused`
- UFW блокирует 80/443
- `ufw status` → должны быть `80/tcp` и `443/tcp` ALLOW

### `certbot fail: DNS not yet propagated, retry in N minutes`
- Норм, запусти повторно через указанное время

---

## nginx

### `nginx -t fail: unknown directive "X"`
- Версия nginx устарела
- На Ubuntu 24.04 — должен быть 1.24. Проверь: `nginx -v`
- Если старая — `apt install nginx-extras`

### `nginx -t fail: duplicate directive`
- Конфликт между твоим vhost и certbot snippet
- Удали дубль из vhost (часто `ssl_session_*` директивы)

### `nginx -t fail: unknown directive "..."` (про регулярки с фигурными скобками)
- Заверни `location ~* "^/regex_with_{n,m}$"` в кавычки

### Сайт открывается по IP но 404 / "welcome to nginx"
- Дефолтный vhost перехватывает запрос
- `rm /etc/nginx/sites-enabled/default && systemctl reload nginx`

### 502 Bad Gateway
- Приложение не запущено или слушает не тот порт
- `pm2 list` (для Node) или `systemctl status <app>` (Python)
- Проверь что приложение слушает на 127.0.0.1:<port>, тот же что в nginx upstream

### 504 Gateway Timeout
- Приложение долго отвечает
- Увеличь `proxy_read_timeout 120s;` в nginx vhost

---

## PM2 / Node

### `pm2: command not found`
- Не установлен глобально
- `npm install -g pm2`

### Приложение постоянно перезапускается
- `pm2 logs <app>` покажет ошибку
- Часто: missing env vars, missing deps, OOM

### `Error: Cannot find module '...'`
- `npm ci` пропущен или фейлнулся
- Зайди в папку, `npm ci`, потом `pm2 reload <app>`

### OOM на маленьком VPS при build
- `node --max-old-space-size=2048 ./node_modules/.bin/astro build`
- Или билди локально, потом scp

### Node version mismatch
- Astro 6 требует Node ≥22
- `node -v && npm -v`
- Если меньше — переустанови через NodeSource

---

## Python

### `ModuleNotFoundError`
- venv не активирован или зависимости не поставлены
- `cd /var/www/<app> && .venv/bin/pip install -r requirements.txt`

### `gunicorn: command not found`
- В venv не установлен
- `.venv/bin/pip install gunicorn`

### systemd unit не стартует
- `journalctl -u <app>.service -n 50` покажет почему
- Часто: пути в `WorkingDirectory` или `ExecStart` неправильные

---

## Docker

### `permission denied on /var/run/docker.sock`
- Юзер не в группе docker
- `usermod -aG docker <user>` + relogin

### `docker compose up` фейлится `port already in use`
- Уже что-то слушает на этом порту
- `ss -tlnp | grep <port>` чтоб найти
- Поменяй порт в docker-compose.yml

### Контейнер запускается, но nginx 502
- Проверь что контейнер действительно слушает на 127.0.0.1, а не 172.x.x.x
- В docker-compose.yml: `"127.0.0.1:8080:8080"` (не `"8080:8080"`)

---

## GitHub Actions

### Workflow fails: `Permission denied (publickey)`
- SSH-ключ в GitHub Secrets неправильный
- Проверь что скопировал ВЕСЬ блок включая `BEGIN OPENSSH PRIVATE KEY` и `END OPENSSH PRIVATE KEY`
- На сервере: `cat /root/.ssh/authorized_keys` — должна быть строка с публичным ключом

### Workflow зависает на `ssh-keyscan`
- Hostname/IP в `SSH_HOST` неправильный
- Проверь secrets в repo settings

### Deploy запустился, упал на `npm ci`
- Сервер не имеет доступа к npm registry
- Проверь: `curl -I https://registry.npmjs.org`
- Если RU блокирует — настрой зеркало `npm config set registry https://registry.npmmirror.com`

### `git pull` фейлится: `Permission denied`
- GitHub deploy key (для git pull) не настроен или испортился
- Проверь `/root/.ssh/github_deploy` существует и `/root/.ssh/config` указывает на него

---

## Диск / RAM

### `No space left on device`
- `df -h` покажет где забилось
- Часто: журналы в `/var/log` или Docker images
- Чистка:
  ```bash
  journalctl --vacuum-size=500M
  apt clean
  docker system prune -a   # только если используешь Docker
  npm cache clean --force
  ```

### Постоянный swap usage > 2GB
- RAM не хватает
- Краткосрочно: удали неиспользуемые сервисы (`pm2 delete <app>`, `systemctl stop <app>`)
- Долгосрочно: апгрейд тарифа VPS

---

## Бэкапы

### Не запускается по cron
- Проверь cron: `cat /etc/cron.d/<app>-backup`
- Лог: `tail -50 /var/log/<app>/backup.log`
- Запусти руками: `bash /opt/<app>/backup.sh`

### Бэкап маленький (<1KB)
- Tar скорее всего пропустил все файлы (нет .env? нет nginx-конфигов?)
- Проверь пути в `/opt/<app>/backup.sh`

---

## Провайдер / биллинг

### Beget просит подтверждение карты / 2FA при оплате
- Это нормально, новый аккаунт = ручная модерация. Обычно 5-30 мин.
- Альтернатива: оплатить через СБП (если у тебя РФ-счёт) — это в Beget есть в личном кабинете → Финансы → Пополнение.
- Если карта зарубежная и не проходит — Timeweb Cloud принимает почти любые, REG.ru тоже.

### Забыл пароль root / потерял SSH-ключ
- **Beget**: Кабинет → VPS → твой сервер → "Перезагрузить" с галкой "Сбросить пароль". Новый придёт на email через 1-2 минуты.
- **Timeweb Cloud**: серверы → ⋮ → "Сбросить root-пароль". Перезагрузит сервер.
- **REG.ru**: панель → VDS → "Доступы" → "Сбросить пароль".
- **Selectel**: панель → "Облачные серверы" → выбрать → "Сбросить пароль".
- После сброса — заново сделай Phase 1 (генерация SSH-ключа, отключение парольного входа).

### Домен «отвалился», не открывается
- Проверь оплачен ли домен у регистратора (часто забывают продлить — отключается на следующий день после expiry).
- Whois: `whois <domain> | grep -i expir`

---

## Сайт открывается, но...

### `403 Forbidden` на главной
- Чаще всего — права на `/var/www/<project>` или владелец директории.
- Фикс: `chown -R www-data:www-data /var/www/<project> && find /var/www/<project> -type d -exec chmod 755 {} \; && find /var/www/<project> -type f -exec chmod 644 {} \;`
- Для Node SSR — на самом деле должно быть проксирование на :3000, проверь vhost: `grep proxy_pass /etc/nginx/sites-enabled/<domain>`

### `502 Bad Gateway`
- Приложение упало или не слушает порт.
- Node: `pm2 list` и `pm2 logs <app> --lines 50`
- Python: `systemctl status <project>.service && journalctl -u <project> -n 50`
- Docker: `docker compose ps && docker compose logs --tail=50`

### Сайт работает, но HTTPS-замочка нет
- Сертификат не получен или не подключён в vhost.
- Проверь: `certbot certificates` (должен показать твой домен)
- Проверь vhost: `grep -E 'ssl_certificate|listen 443' /etc/nginx/sites-enabled/<domain>`
- Если certbot не отрабатывал — повтори: `certbot --nginx -d <domain> -d www.<domain>`

### Браузер показывает «небезопасное соединение»
- Сертификат self-signed или истёк.
- `certbot certificates` покажет дату истечения. Если меньше 30 дней — `certbot renew`.
- Если показывает «mixed content» — в коде есть `http://` ссылки на ассеты, замени на `https://` или относительные.

---

## Если ничего не помогает

1. Скопируй полный текст ошибки
2. Скажи Claude в чате: "вот такая ошибка, помоги" + вставь ошибку
3. Claude разберётся

Можно также сказать "разверни всё с нуля" — Claude перезапустит весь процесс с проверками на каждом шаге.
