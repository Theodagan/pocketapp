.DEFAULT_GOAL := help

MAKEFILE_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
ENV_FILE ?= $(MAKEFILE_DIR).env
COMPOSE_FILE ?= $(MAKEFILE_DIR)devops/docker-compose.yml
COMPOSE_DEV_FILE ?= $(MAKEFILE_DIR)devops/docker-compose.dev.yml
COMPOSE ?= docker compose --project-directory $(MAKEFILE_DIR) -f $(COMPOSE_FILE)
COMPOSE_DEV ?= $(COMPOSE) -f $(COMPOSE_DEV_FILE)
FRONTEND_DIR ?= $(MAKEFILE_DIR)frontend
PB_ADMIN_EMAIL ?= admin@example.local
PB_ADMIN_PASSWORD ?= changeme123!
ROOT_URL ?=
SKIP_ENV_VALIDATION ?= 0

.PHONY: help env validate-env build up dev down restart rebuild logs ps pb-superuser bootstrap migrate test

help:
	@printf '%s\n' 'Available commands:'
	@printf '%s\n' '  make env           Create local .env defaults'
	@printf '%s\n' '  make bootstrap     Start stack and create PocketBase superuser'
	@printf '%s\n' '  make build         Rebuild Docker images (--no-cache)'
	@printf '%s\n' '  make up            Start production-like stack through nginx'
	@printf '%s\n' '  make dev           Start Angular dev server, nginx, and PocketBase'
	@printf '%s\n' '  make down          Stop Docker services'
	@printf '%s\n' '  make restart       Restart Docker services'
	@printf '%s\n' '  make rebuild       Stop, rebuild, and start stack'
	@printf '%s\n' '  make logs          Follow Docker logs'
	@printf '%s\n' '  make ps            Show Docker service status'
	@printf '%s\n' '  make pb-superuser  Create or update PocketBase superuser'
	@printf '%s\n' '  make migrate       Apply pending PocketBase migrations'
	@printf '%s\n' '  make test          Run frontend tests'

env:
	@if [ ! -f "$(ENV_FILE)" ]; then cp "$(MAKEFILE_DIR).env.example" "$(ENV_FILE)"; fi
	@if ! grep -q '^PB_ADMIN_EMAIL=' "$(ENV_FILE)"; then printf '\nPB_ADMIN_EMAIL=%s\n' '$(PB_ADMIN_EMAIL)' >> "$(ENV_FILE)"; fi
	@if ! grep -q '^PB_ADMIN_PASSWORD=' "$(ENV_FILE)"; then printf 'PB_ADMIN_PASSWORD=%s\n' '$(PB_ADMIN_PASSWORD)' >> "$(ENV_FILE)"; fi
	@if ! grep -q '^POCKETBASE_URL=' "$(ENV_FILE)"; then printf 'POCKETBASE_URL=%s\n' '/pb' >> "$(ENV_FILE)"; fi
	@if ! grep -q '^UPLOAD_BODY_LIMIT=' "$(ENV_FILE)"; then printf 'UPLOAD_BODY_LIMIT=%s\n' '20MB' >> "$(ENV_FILE)"; fi

validate-env:
	@if [ "$(SKIP_ENV_VALIDATION)" = "1" ]; then exit 0; fi; \
	POCKETBASE_URL_FROM_ENV="$${POCKETBASE_URL:-}"; \
	UPLOAD_BODY_LIMIT_FROM_ENV="$${UPLOAD_BODY_LIMIT:-}"; \
	POCKETBASE_URL=""; \
	UPLOAD_BODY_LIMIT=""; \
	if [ -f "$(ENV_FILE)" ]; then \
		POCKETBASE_URL="$$(grep -m1 '^POCKETBASE_URL=' "$(ENV_FILE)" | cut -d= -f2-)"; \
		UPLOAD_BODY_LIMIT="$$(grep -m1 '^UPLOAD_BODY_LIMIT=' "$(ENV_FILE)" | cut -d= -f2-)"; \
	fi; \
	if [ -n "$$POCKETBASE_URL_FROM_ENV" ]; then POCKETBASE_URL="$$POCKETBASE_URL_FROM_ENV"; fi; \
	if [ -n "$$UPLOAD_BODY_LIMIT_FROM_ENV" ]; then UPLOAD_BODY_LIMIT="$$UPLOAD_BODY_LIMIT_FROM_ENV"; fi; \
	if [ -z "$$POCKETBASE_URL" ] && [ -n "$(ROOT_URL)" ]; then POCKETBASE_URL="$(ROOT_URL)pb"; fi; \
	if [ -z "$$POCKETBASE_URL" ]; then \
		printf '%s\n' 'POCKETBASE_URL is required. Run make env for local defaults.' >&2; \
		exit 1; \
	fi; \
	if [ -z "$$UPLOAD_BODY_LIMIT" ]; then \
		printf '%s\n' 'UPLOAD_BODY_LIMIT is required. Run make env for local defaults.' >&2; \
		exit 1; \
	fi; \
	case "$$POCKETBASE_URL" in \
		/*|http://*|https://*) ;; \
		*) printf '%s\n' 'POCKETBASE_URL must start with /, http://, or https://.' >&2; exit 1 ;; \
	esac; \
	if ! printf '%s\n' "$$UPLOAD_BODY_LIMIT" | grep -Eq '^[0-9]+([kKmMgG][bB]?)?$$'; then \
		printf '%s\n' 'UPLOAD_BODY_LIMIT must be an integer byte value or use K, KB, M, MB, G, or GB suffix.' >&2; \
		exit 1; \
	fi

build: validate-env
	$(COMPOSE) build --no-cache

up: validate-env
	$(if $(ROOT_URL),POCKETBASE_URL=$(ROOT_URL)pb,) $(COMPOSE) up -d --build

dev: validate-env
	$(if $(ROOT_URL),POCKETBASE_URL=$(ROOT_URL)pb,) $(COMPOSE_DEV) up -d --build

down:
	$(COMPOSE_DEV) down

restart: down up

rebuild: down build up

logs:
	$(COMPOSE_DEV) logs -f

ps:
	$(COMPOSE_DEV) ps

pb-superuser:
	@if [ -f "$(ENV_FILE)" ]; then set -a; . "$(ENV_FILE)"; set +a; fi; \
	: "$${PB_ADMIN_EMAIL:=$(PB_ADMIN_EMAIL)}"; \
	: "$${PB_ADMIN_PASSWORD:=$(PB_ADMIN_PASSWORD)}"; \
	$(COMPOSE) exec -T pocketbase /pb/pocketbase superuser upsert "$$PB_ADMIN_EMAIL" "$$PB_ADMIN_PASSWORD"

bootstrap: up pb-superuser
	@if [ -f "$(ENV_FILE)" ]; then set -a; . "$(ENV_FILE)"; set +a; fi; \
	: "$${NGINX_PORT:=4200}"; \
	: "$${POCKETBASE_PORT:=8090}"; \
	: "$${PB_ADMIN_EMAIL:=$(PB_ADMIN_EMAIL)}"; \
	printf 'App: http://localhost:%s\nPocketBase admin: http://localhost:%s/pb/_/\nSuperuser: %s\n' "$$NGINX_PORT" "$$NGINX_PORT" "$$PB_ADMIN_EMAIL"

migrate:
	$(COMPOSE) exec pocketbase /pb/pocketbase migrate

test:
	cd "$(FRONTEND_DIR)" && bun run test -- --runInBand
