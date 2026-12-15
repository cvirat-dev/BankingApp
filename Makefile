.PHONY: build generate-api run-dev run-prod clean check-env-local
.PHONY: test test-auth backend-up backend-down frontend-dev

# OS-Erkennung: Windows_NT = Windows, sonst Linux/Mac (auch WSL und Dev Container)
ifeq ($(OS),Windows_NT)
    MVNW = mvnw.cmd
    TEST_AUTH = pwsh -File scripts/auth-smoke-test.ps1
    TEST_ALL = pwsh -File scripts/run-all-tests.ps1
else
    MVNW = ./mvnw
    TEST_AUTH = bash scripts/auth-smoke-test.sh
    TEST_ALL = bash scripts/run-all-tests.sh
endif

generate-api: check-env-local
	docker compose up -d konto-service benachrichtigung-service
	docker compose --profile codegen run --rm api-generator
	docker compose stop konto-service benachrichtigung-service

build:
	cd konto-service && $(MVNW) clean package
	cd benachrichtigung-service && $(MVNW) clean package

check-env-local:
	$(if $(wildcard .env.local),,$(error .env.local fehlt. Bitte .env.local.example nach .env.local kopieren und DEMO_PASSWORD setzen))

run-dev: check-env-local build
	docker compose --env-file .env.dev up --build

run-prod: check-env-local build
	docker compose --env-file .env.prod up --build

test:
	$(TEST_ALL)

test-auth:
	$(TEST_AUTH)

# Nur die Backends im Hintergrund starten (für ng serve mit Proxy)
backend-up: check-env-local build
	docker compose --env-file .env.dev up -d --build konto-service benachrichtigung-service

backend-down:
	docker compose stop konto-service benachrichtigung-service

# Angular-Dev-Server mit Proxy auf die Backends
frontend-dev:
	cd banking-frontend && npx ng serve --configuration proxy --host 0.0.0.0

clean:
	docker compose down -v