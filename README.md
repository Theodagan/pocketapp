# Angular PocketBase nginx Template

Reusable Angular 21 + PocketBase + nginx starter for one-domain deployments.

## Architecture

The public domain is split by path:

| URL | Service |
| --- | --- |
| `https://domain.ext/` | Angular SPA |
| `https://domain.ext/pb/` | PocketBase API and admin UI |

nginx strips the `/pb/` prefix before proxying to PocketBase, so the frontend can use `/pb` as its PocketBase base URL.

## Structure

```text
frontend/      Angular 21 modular monolith app
pocketbase/    PocketBase backend, migrations, hooks, local data placeholder
devops/        Docker Compose, app Dockerfiles, nginx reverse proxy
Makefile       Local workflow wrapper
```

Frontend feature ownership is intentional. Auth code lives under `frontend/src/app/features/auth/`, including `auth.service.ts`, `auth.guard.ts`, and `guest.guard.ts`.

## Auth

Included auth pieces:

- Login page at `/login`
- Register page at `/register`
- Protected dashboard at `/dashboard`
- PocketBase `users` collection auth
- Functional Angular route guards
- Runtime PocketBase URL from `/config.js`

## Local Frontend Only

```bash
cd frontend
bun install
bun run start
```

The frontend defaults to `POCKETBASE_URL=/pb`, so use the full Docker stack for auth unless you also proxy PocketBase locally.

## Full Docker Development

```bash
make env
make dev
```

Open:

- App: `http://localhost:4200/`
- PocketBase admin through nginx: `http://localhost:4200/pb/_/`
- PocketBase direct port: `http://localhost:8090/_/`

Create the first PocketBase superuser:

```bash
make pb-superuser
```

Or start and create it in one step:

```bash
make bootstrap
```

## Production-Like Run

```bash
make env
make up
```

The production app image builds Angular into static files, serves them with nginx, and the outer nginx container keeps the one-domain `/pb/` proxy.

## Environment

Copy `.env.example` to `.env` through `make env` and adjust values:

```env
NGINX_PORT=4200
POCKETBASE_PORT=8090
POCKETBASE_URL=/pb
PB_ADMIN_EMAIL=admin@example.local
PB_ADMIN_PASSWORD=changeme123!
UPLOAD_BODY_LIMIT=20MB
```

For a real domain, keep `POCKETBASE_URL=/pb` when app and PocketBase are served from the same host.

## Make Targets

```bash
make help
make env
make dev
make up
make down
make logs
make ps
make pb-superuser
make migrate
make test
```

## PocketBase Data

`pocketbase/pb_data/` is intentionally empty except for `.gitkeep`. Do not commit generated databases, backups, or uploaded storage.
