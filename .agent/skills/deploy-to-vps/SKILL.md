---
name: deploy-to-vps
description: Пошагово развернуть любой веб-проект (сайт, веб-приложение, API, статика) на VPS-сервер с полным production-стеком. Триггерится когда пользователь говорит "разверни на сервер", "залить на VPS", "переехать с Vercel/Tilda", "опубликовать сайт", "deploy to server", "хочу свой сервер для проекта", "нужен хостинг", "купить VPS". Поддерживает Astro, Next.js, Nuxt, SvelteKit, Vite, статический HTML, Node.js API, Python (FastAPI/Flask/Django), Docker. Russia-friendly — рекомендует Beget/Timeweb/REG.ru/Selectel, не использует Vercel/Cloudflare. Включает универсальный hardening (firewall, fail2ban, BBR, auto-upgrades), HTTPS через Let's Encrypt, GitHub Actions для авто-деплоя, мониторинг Netdata, ежедневные бэкапы.
---

# deploy-to-vps — навык развёртывания на VPS

Ты ведёшь пользователя ЗА РУКУ — он может вообще ничего не понимать в серверах. Объясняй как для младшего брата. Никаких "ну вы же знаете что такое X". Если что-то непонятно — объясни одним предложением, без лекций.

## Главный принцип

**Один шаг — один вопрос.** Не вали 5 вопросов сразу. Спроси, дождись ответа, иди дальше. Лучше задать 10 вопросов по одному, чем 1 раз 10 пунктов.

---

## ФАЗА 0 — Discovery (узнаём ситуацию)

Задавай эти вопросы по одному, в порядке. После каждого ответа решай, что спросить дальше.

### Вопрос 1 — что у пользователя есть из проекта
> "У тебя уже есть код проекта который нужно деплоить? Если да — где он лежит? (путь к папке локально / GitHub-репозиторий / нет, ещё не создал)"

**Реакции:**
- Есть папка локально → попроси путь, прочитай `package.json` / `requirements.txt` / `Dockerfile` чтобы понять стек
- Есть GitHub → попроси URL репозитория. Если приватный — позже сгенерируем deploy key
- Нет ничего → "ОК, мы сейчас просто подготовим сервер. Когда у тебя будет проект — повторно запустим скрипт деплоя"

### Вопрос 2 — VPS
> "У тебя уже есть VPS-сервер?"

**Если ДА** → спроси: "Какой провайдер? (Beget / Timeweb / REG.ru / Selectel / другой) И есть ли у тебя данные подключения — IP, логин, пароль или SSH-ключ?"

**Если НЕТ** → переходи в режим **выбора провайдера**. Прочитай `docs/providers-vps.md`, покажи топ-3 рекомендации в виде таблицы, объясни выбор. По умолчанию рекомендуй **Beget** (партнёрский кэшбэк, простая панель, хорошая поддержка). Дай ссылку на регистрацию и пошаговую инструкцию что выбрать в конструкторе VPS:
- Минимум: 2 vCPU / 4 GB RAM / 40 GB NVMe
- ОС: Ubuntu 24.04 LTS
- Регион: ближайший к целевой аудитории
- Цена ориентир: 800-1500 ₽/мес

После того как купит — попроси скриншот или текст с данными подключения.

### Вопрос 3 — домен
> "У тебя есть домен для сайта? Если да — какой?"

**Если ДА** → спроси где зарегистрирован (для DNS-инструкций позже)

**Если НЕТ** → "ОК, сначала развернём по IP. Домен можно добавить в любой момент позже." Не уговаривай купить — это его решение.

### Вопрос 4 — авто-деплой
> "Хочешь чтобы изменения в коде автоматом обновляли сайт когда ты пушишь в GitHub? Если да — мне понадобится доступ к репозиторию"

**Если нет GitHub** → пропускай Phase 7 (auto-deploy)

---

## ФАЗА 1 — SSH-доступ к серверу

### Сценарий A: у пользователя есть SSH-ключ на машине
Спроси путь к приватному ключу (обычно `~/.ssh/id_ed25519` или `~/.ssh/id_rsa`).
Проверь подключение: `ssh -i <key> root@<ip> 'whoami && hostnamectl'`

### Сценарий B: у пользователя есть только пароль
1. Сгенерируй SSH-ключ локально для этого сервера:
   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/<projectname>_vps -N "" -C "<projectname>-deploy"
   ```
2. Скопируй публичный ключ на сервер. **Самый простой способ** — `ssh-copy-id` (есть везде, спросит пароль интерактивно):
   ```bash
   ssh-copy-id -i ~/.ssh/<projectname>_vps.pub -o StrictHostKeyChecking=accept-new root@<IP>
   ```
   Скажи пользователю: «сейчас будет один раз попросит пароль root — введи». **НЕ** вставляй пароль в команду — попадёт в bash history.

   Если автоматизация всё-таки нужна (CI и т.п.) — `sshpass` (на macOS его больше нет в core homebrew: `brew install hudochenkov/sshpass/sshpass`).
3. Проверь подключение по ключу: `ssh -i ~/.ssh/<projectname>_vps root@<ip> 'whoami'`
4. Если всё ОК — предложи отключить парольный SSH в `/etc/ssh/sshd_config` (`PasswordAuthentication no`)
5. Сохрани информацию о ключе в `<project>/.claude/credentials.md` (создай если нет, добавь в `.gitignore`)

### Сценарий C: пароль в открытом виде в чате — угроза безопасности
Если пользователь прислал пароль прямо в сообщении:
1. **Сразу успокой**: «Пароль ушёл только мне (Claude) на твоей машине, наружу не ушёл. Но он остался в истории чата — поэтому через 2 минуты, после того как переключим сервер на SSH-ключ, мы старый пароль сменим/отключим. Это нормальный flow, не паникуй.»
2. Действуй по сценарию B
3. После создания ключа предложи поменять пароль root: `ssh ... 'passwd root'` (укажет интерактивно новый)
4. Дополнительно — отключи парольный SSH совсем: в `/etc/ssh/sshd_config` поставь `PasswordAuthentication no` и `systemctl reload sshd`. После этого даже если старый пароль кто-то увидит — войти не сможет.

### Сценарий D: нет ничего, не знает как генерировать ключи
Объясни одним абзацем что такое SSH-ключ ("замок и ключ — публичный кладём на сервер, приватный храним у себя"), потом действуй по сценарию B.

**ВАЖНО:** все credentials, ключи, пароли — сохраняй в `<project>/.claude/credentials.md` (НЕ КОММИТЯТСЯ В GIT). Если файла нет — создай и добавь `.claude/` в `.gitignore`.

---

## ФАЗА 2 — Базовая закалка сервера (универсально для всех)

Запусти на сервере: `scripts/base-hardening.sh`

Что делает:
- Swap 4 GB
- UFW firewall (открыты только 22, 80, 443)
- fail2ban (защита от перебора SSH)
- TCP BBR + fq qdisc (быстрее загрузка)
- journald cap 1 GB (логи не съедят диск)
- unattended-upgrades (auto security патчи Ubuntu)
- base packages: curl, wget, git, htop, build-essential

Всегда запускай этот скрипт первым шагом, независимо от стека.

---

## ФАЗА 3 — Стек-специфичная установка

Определи стек по файлам проекта или спроси пользователя:

| Файл-маркер | Стек | Скрипт |
|---|---|---|
| `package.json` с `astro` / `next` / `nuxt` / `@sveltejs/kit` / `vite` | Node SSR/SSG | `scripts/node-stack.sh` |
| `package.json` с `express` / `fastify` / `koa` | Node API | `scripts/node-stack.sh` |
| `requirements.txt` / `pyproject.toml` | Python | `scripts/python-stack.sh` |
| `Dockerfile` + `docker-compose.yml` | Docker | `scripts/docker-stack.sh` |
| Только `.html` / `.css` / `index.html` в корне | Static | `scripts/static-stack.sh` |
| Не уверен | Спроси пользователя | — |

Каждый скрипт ставит соответствующий рантайм + nginx + certbot.

---

## ФАЗА 4 — Деплой кода

### Если код на GitHub
1. Сгенерируй на сервере **deploy-key** (read-only):
   ```bash
   ssh ... 'ssh-keygen -t ed25519 -f /root/.ssh/github_deploy -N "" -C "<project>-deploy"'
   ```
2. Покажи пользователю публичный ключ и **скажи добавить** в `https://github.com/<user>/<repo>/settings/keys/new` с галкой "Allow write access" ВЫКЛЮЧЕННОЙ
3. Дождись подтверждения "готово"
4. Настрой SSH-config на сервере:
   ```
   Host github.com
     IdentityFile /root/.ssh/github_deploy
     IdentitiesOnly yes
   ```
5. Клонируй: `git clone git@github.com:<user>/<repo>.git /var/www/<project>`

### Если код локально (нет GitHub)
Предложи 2 варианта:
- **Вариант A** (рекомендую): создать GitHub-репо сейчас, запушить туда, клонировать на сервер. Это включит auto-deploy.
- **Вариант B**: rsync с локальной машины на сервер. Без auto-deploy, обновления вручную.

Выбор за пользователем.

**Если пользователь выбрал A но GitHub-репо у него нет** — помоги создать прямо сейчас:
1. Если есть `gh` CLI: `cd <project> && gh repo create <name> --private --source=. --push`
   Если `gh` не установлен — `brew install gh && gh auth login` (macOS) / [скачать](https://cli.github.com/)
2. Если без `gh`: открой https://github.com/new, попроси пользователя ввести имя, нажать Create. Потом локально:
   ```bash
   cd <project>
   git init && git add . && git commit -m "initial"
   git branch -M main
   git remote add origin git@github.com:<user>/<repo>.git
   git push -u origin main
   ```
3. Если у пользователя нет GitHub-аккаунта вообще — скажи: «Зарегистрируйся на https://github.com/signup, это бесплатно, ~2 минуты». Подожди ответ «готов».

**Если пользователь выбрал B (rsync)**:
```bash
rsync -avz --exclude node_modules --exclude .venv --exclude .git \
  -e "ssh -i ~/.ssh/<projectname>_vps" \
  <local-path>/ root@<IP>:/var/www/<project>/
```
Объясни: после каждого изменения нужно повторять эту команду. Auto-deploy через GitHub Actions работать не будет.

### Установка зависимостей и сборка
По стеку:
- Node: `npm ci && npm run build`
- Python: `python3 -m venv .venv && .venv/bin/pip install -r requirements.txt`
- Docker: `docker compose build`
- Static: ничего, копируем как есть

### .env / секреты
Если в проекте есть `.env.example` — спроси пользователя про значения, помоги заполнить.
**Никогда** не клади `.env` в git. Положи в `<project>/.claude/credentials.md` локально и `scp` на сервер.

---

## ФАЗА 5 — nginx + старт приложения

Подставь шаблон под стек:
- Node SSR → `templates/nginx-node-ssr.conf`
- Static → `templates/nginx-static.conf`
- Python → `templates/nginx-python.conf` + `templates/systemd-app.service`
- Docker → `templates/nginx-docker.conf`

Замени плейсхолдеры (`{{DOMAIN}}`, `{{APP_PATH}}`, `{{PORT}}`, `{{NETDATA_AUTH_FILE}}`).

Активируй: `ln -s /etc/nginx/sites-available/<domain> /etc/nginx/sites-enabled/<domain> && rm -f /etc/nginx/sites-enabled/default`

Проверь: `nginx -t && systemctl reload nginx`

Запусти приложение:
- Node → `pm2 start ecosystem.config.cjs && pm2 save && pm2 startup systemd -u root --hp /root`
- Python → `systemctl enable --now <project>.service`
- Docker → `docker compose up -d`
- Static → ничего, nginx сам отдаёт

Smoke-тест: `curl -sS http://127.0.0.1:<port>/` → должен вернуть 200.

---

## ФАЗА 6 — Домен + SSL

### Если домена пока нет
Скажи: "По IP уже работает. Открой `http://<IP>` чтобы убедиться что всё ОК. SSL добавим когда подключишь домен."

### Если домен есть — DNS
Открой `docs/providers-dns.md`, найди инструкцию под регистратора пользователя. Покажи **точные шаги что нажать в панели**.

Базовые записи для добавления:
```
A    @     <IP>    TTL 300
A    www   <IP>    TTL 300
```

После того как пользователь сохранит, проверяй распространение **в цикле** (не выкатывай SSL раньше):
```bash
for i in {1..30}; do
  R1=$(dig +short @1.1.1.1 <domain> A)
  R2=$(dig +short @8.8.8.8 <domain> A)
  echo "[$(date +%H:%M:%S)] cloudflare=$R1 google=$R2"
  if [ "$R1" = "<IP>" ] && [ "$R2" = "<IP>" ]; then
    echo "✅ DNS пропагнулся"; break
  fi
  sleep 60
done
```

Обычно 5-30 минут для Beget, может быть до часа. **Не пытайся** запустить certbot пока DNS не пропагнулся — Let's Encrypt вернёт ошибку и заблокирует на 1 час по rate limit.

Скажи пользователю: «DNS обновляется по миру 5-30 минут. Я жду — можешь пока попить чаю.»

### SSL через certbot
```bash
ssh ... "certbot --nginx -d <domain> -d www.<domain> --non-interactive --agree-tos -m <email> --redirect"
```

Проверь:
```bash
curl -sI https://<domain>/ | head -5
```

Должно быть `HTTP/2 200` + `strict-transport-security` header.

---

## ФАЗА 7 — Auto-deploy через GitHub Actions

**Только если код на GitHub.**

1. На сервере создай скрипт `/opt/<project>/deploy.sh` из `templates/deploy-server.sh` (подставь пути)
2. Сгенерируй второй SSH-ключ (отдельно от deploy-key для git pull):
   ```bash
   ssh-keygen -t ed25519 -f /root/.ssh/github_actions -N "" -C "github-actions-<project>"
   ```
3. Добавь публичный ключ в `~/.ssh/authorized_keys` с **forced command** (ключ может только запустить deploy.sh):
   ```
   command="/opt/<project>/deploy.sh",no-port-forwarding,no-X11-forwarding ssh-ed25519 AAAA...
   ```
4. **Покажи пользователю приватный ключ** и **попроси добавить** в `https://github.com/<user>/<repo>/settings/secrets/actions/new`. Перед тем как показать длинный блок BEGIN/END, скажи пользователю:
   > «Сейчас покажу длинный блок ключа — это нормально. Скопируй ЦЕЛИКОМ (включая `-----BEGIN OPENSSH PRIVATE KEY-----` и `-----END OPENSSH PRIVATE KEY-----`). Этот ключ нужен только GitHub'у — он не имеет прав на сервере кроме запуска одного скрипта deploy.sh (мы это настроили на шаге 3).»

   Добавить в Repository Secrets:
   - `SSH_PRIVATE_KEY` = весь блок BEGIN/END
   - `SSH_HOST` = IP сервера
   - `SSH_USER` = `root`
5. Положи в репо `.github/workflows/deploy.yml` из `templates/github-actions.yml` (подставь secrets-имена)
6. Закоммить и запушь
7. Покажи где смотреть прогресс: `https://github.com/<user>/<repo>/actions`
8. Дождись успешного первого автодеплоя

---

## ФАЗА 8 — Мониторинг

Запусти `scripts/monitoring.sh` — поставит Netdata + nginx reverse-proxy с basic auth.

Сохрани сгенерированный пароль в `<project>/.claude/credentials.md`.

Покажи пользователю URL: `https://<domain>/netdata/` (или `http://<IP>/netdata/` если без домена).

---

## ФАЗА 9 — Бэкапы

Запусти `scripts/backup.sh <project_name>` — настроит ежедневный бэкап в `/var/backups/<project>/` с retention 14 дней.

**Что бэкапится:**
- `.env` (production-секреты)
- nginx-конфиги
- TLS-сертификаты Let's Encrypt
- PM2 dump
- Любые runtime-данные (если есть DB локально — добавь в backup.sh)

**Что НЕ бэкапится:**
- Код → уже на GitHub
- node_modules / .venv → восстанавливаются из package-lock/requirements
- dist/ build → восстанавливается командой build

**Объясни пользователю:** "Локальный бэкап защищает от случайных удалений и ошибок конфига. Если умрёт весь VPS — нужен off-site бэкап (Beget Object Storage / Selectel S3 / Yandex Object Storage). Это можно добавить позже."

---

## ФАЗА 10 — Финальная сводка

Покажи пользователю итоговый отчёт:

```
╔════════════════════════════════════════════════════════╗
║  🎉 РАЗВЁРТКА ЗАВЕРШЕНА                                ║
╠════════════════════════════════════════════════════════╣
║  Сайт:          https://<domain> (или http://<IP>)     ║
║  Сервер:        <IP> (<provider>)                      ║
║  SSL:           Let's Encrypt, до <date>, auto-renew  ║
║  Auto-deploy:   git push → live за ~50 сек             ║
║  Мониторинг:    https://<domain>/netdata/              ║
║  Бэкапы:        ежедневно 03:30 UTC, retention 14д    ║
║                                                        ║
║  Все пароли:    <project>/.claude/credentials.md      ║
╚════════════════════════════════════════════════════════╝
```

**Скажи пользователю прямо**: «Открой https://<domain> в браузере прямо сейчас — должен загрузиться твой сайт с замочком (HTTPS) в адресной строке. Если не открылся или есть warning — скажи мне, проверим.»

Дождись подтверждения «работает». Если не работает — иди в `docs/troubleshooting.md`.

Запиши финальное состояние в `<project>/docs/INFRA.md` (создай если нет) — будущие сессии Claude должны иметь полную картину.

---

## Обработка ошибок

### nginx -t fails
Покажи полный вывод. Чаще всего:
- `unknown directive "X"` → версия nginx слишком старая, проверь `nginx -v`
- `duplicate directive` → конфликт с certbot snippet, удалить из vhost

### Build fails
- Node version mismatch → `nvm use` локально, обнови `node_args` в ecosystem
- OOM на маленьком VPS → увеличь swap до 8GB или собирай локально + scp

### certbot fails
- `unauthorized` → DNS ещё не пропагнулся, подожди 10 мин
- `too many failed authorizations` → лимит 5/час, ждать
- `connection refused` → UFW блочит 80/443, проверь `ufw status`

### Дальнейшие проблемы → читай `docs/troubleshooting.md`

---

## Стиль общения

- Терсе. Без "ну вы же понимаете". Объясняй как пятилетнему когда надо
- На каждом шаге показывай что произошло — не молчи во время длинных команд
- Если ошибка — сначала покажи в чём дело, потом предложи фикс
- Если несколько вариантов — рекомендуй один, объясни почему
- Не задавай "хочешь ли ты X" если уже договорились что делаем X
