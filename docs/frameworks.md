# Поддержка фреймворков

Навык покрывает основные веб-стеки. Для каждого — какие настройки/адаптеры нужны.

---

## Astro (SSR + SSG)

### Адаптер
Для собственного сервера нужен `@astrojs/node`:
```bash
npm install @astrojs/node
```

В `astro.config.mjs`:
```js
import node from '@astrojs/node';
export default defineConfig({
  output: 'server',
  adapter: node({ mode: 'standalone' })
});
```

### Build
```bash
npm run build
# → создаст dist/server/entry.mjs
```

### Запуск (через PM2)
- ENTRY: `dist/server/entry.mjs`
- PORT: 3000

---

## Next.js (App Router / Pages Router)

### Запуск в standalone mode (рекомендую)
В `next.config.js`:
```js
module.exports = {
  output: 'standalone'
};
```

Build:
```bash
npm run build
# → создаст .next/standalone/server.js
```

PM2 ENTRY: `.next/standalone/server.js`

### Альтернатива — `next start`
PM2 ENTRY: `node_modules/.bin/next` с args `start`

---

## Nuxt 3

### Build
```bash
npm run build
# → создаст .output/server/index.mjs
```

PM2 ENTRY: `.output/server/index.mjs`
Подхватывает `process.env.PORT` автоматически.

---

## SvelteKit

### Адаптер для Node
```bash
npm install -D @sveltejs/adapter-node
```

В `svelte.config.js`:
```js
import adapter from '@sveltejs/adapter-node';
export default {
  kit: { adapter: adapter() }
};
```

Build:
```bash
npm run build
# → создаст build/index.js
```

PM2 ENTRY: `build/index.js`

---

## Vite (статика)

```bash
npm run build
# → создаст dist/
```

Используй `templates/nginx-static.conf`, ROOT_PATH = `/var/www/<project>/dist`

---

## Статический HTML/CSS/JS

```bash
# просто скопируй файлы на сервер
rsync -avz ./public/ root@<IP>:/var/www/<project>/
```

`templates/nginx-static.conf` с ROOT_PATH = `/var/www/<project>/`

---

## Express / Fastify / Koa (Node API)

PM2 ENTRY: твой основной файл (например `index.js`, `server.js`, `app.js`)

В коде должен слушать `process.env.PORT`:
```js
const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '127.0.0.1';
app.listen(PORT, HOST);
```

---

## FastAPI (Python)

### Установка
```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/pip install uvicorn[standard]
```

### systemd ExecStart
```
.venv/bin/uvicorn main:app --host 127.0.0.1 --port 8000 --workers 2
```

Если в проекте нет `requirements.txt` — создай:
```
fastapi>=0.110
uvicorn[standard]>=0.27
```

---

## Flask (Python)

### Установка
```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/pip install gunicorn
```

### systemd ExecStart
```
.venv/bin/gunicorn app:app --bind 127.0.0.1:8000 --workers 3 --worker-class gevent
```

(где `app:app` = `файл:переменная_app`)

---

## Django

### Установка
```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/pip install gunicorn
.venv/bin/python manage.py migrate
.venv/bin/python manage.py collectstatic --noinput
```

### systemd ExecStart
```
.venv/bin/gunicorn myproject.wsgi:application --bind 127.0.0.1:8000 --workers 3
```

### nginx static (раскомментируй в шаблоне)
```nginx
location /static/ {
    alias /var/www/myproject/staticfiles/;
    expires 1y;
    add_header Cache-Control "public, immutable";
}
location /media/ {
    alias /var/www/myproject/media/;
}
```

---

## Go (бинарник)

### Build
```bash
go build -o server ./cmd/server
```

### systemd ExecStart
```
/var/www/<project>/server
```

В коде слушать `os.Getenv("PORT")` (по умолчанию 8000).

---

## Docker / Docker Compose

### Подготовка
В `docker-compose.yml` твой основной сервис **должен пробрасывать порт только на localhost**:

```yaml
services:
  web:
    image: ...
    ports:
      - "127.0.0.1:8080:8080"   # НЕ "8080:8080" — это откроет наружу
    restart: unless-stopped
```

### Запуск
```bash
docker compose up -d
```

`templates/nginx-docker.conf` с APP_PORT = 8080 (тот, что ты прокинул на хост)

### Update
```bash
git pull
docker compose up -d --build
```

---

## Что навык умеет автоматически определять

Если у тебя в проекте есть **один** из этих файлов, навык сам выберет стек:

| Файл | Стек |
|---|---|
| `package.json` с `"astro"` в deps | Astro Node |
| `package.json` с `"next"` в deps | Next.js |
| `package.json` с `"nuxt"` в deps | Nuxt |
| `package.json` с `"@sveltejs/kit"` | SvelteKit |
| `package.json` с `"express"` / `"fastify"` / `"koa"` | Node API |
| `package.json` с `"vite"` (без SSR-фреймворка) | Vite static |
| `requirements.txt` или `pyproject.toml` | Python |
| `Dockerfile` + `docker-compose.yml` | Docker |
| Только `.html`/`.css`/`.js` в корне | Static |

Если несколько — навык спросит уточнение.
