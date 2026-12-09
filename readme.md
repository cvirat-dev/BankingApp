[![CI](https://github.com/cvirat-dev/BankingApp/actions/workflows/ci.yml/badge.svg)](https://github.com/cvirat-dev/BankingApp/actions/workflows/ci.yml)

[![Azure CD](https://github.com/cvirat-dev/BankingApp/actions/workflows/deploy-azure.yml/badge.svg)](https://github.com/cvirat-dev/BankingApp/actions/workflows/deploy-azure.yml)

# Banking App – Microservices Demo

A small fullstack banking app I built to try out Java/Spring Boot microservices with an Angular frontend.

## Tech Stack

- Backend: Java 21, Spring Boot 4, Spring Security, Spring Data JPA, H2
- Frontend: Angular 17, TypeScript, STOMP over WebSocket
- Infrastructure: Docker Compose, Azure Container Apps, Azure Static Web Apps, GitHub Actions

## Architecture

```text
+------------------+   REST (Basic Auth)    +--------------------------+
|                  | ---------------------> | Konto Service :8081      |
| Angular Frontend |                        | accounts, bookings,      |
| :4200            |                        | transactions             |
|                  |                        +--------------------------+
|                  |                                     | REST (Basic Auth)
|                  |                                     v
|                  |   WebSocket (ticket)   +--------------------------+
|                  | <--------------------> | Benachrichtigung Service |
|                  |                        | :8082  notifications     |
+------------------+                        +--------------------------+
```

- **Konto Service** manages accounts, bookings and transactions and reports every change to the Benachrichtigung Service.
- **Benachrichtigung Service** stores those notifications and pushes them live to the frontend.

## Authentication

The app is protected by a single demo user – simple, but enough for a public demo.

- Both services use **HTTP Basic Auth** via Spring Security, stateless, without sessions. Only the health endpoint is public.
- The frontend has a **login page**. After login, an interceptor adds the credentials to every API call; a `401` logs you out again.
- The services also talk to each other with the same credentials.
- Browsers can't send auth headers on a WebSocket handshake, so the frontend first fetches a **one-time ticket** (valid for 30 s) and connects with it.
- After 20 failed logins per minute, an IP gets blocked briefly (`429`).

The password is never in the repo. Locally it comes from `.env.local`, on Azure from a GitHub secret.

## Getting Started

You need Docker and GNU Make.

First, set up your local credentials:

```bash
cp .env.local.example .env.local   # then set DEMO_PASSWORD
```

Then start everything:

```bash
make run-dev    # or: make run-prod
```

Alternatively use `.\scripts\build-and-run.ps1` (PowerShell).

Open [http://localhost:4200](http://localhost:4200) and log in with the credentials from `.env.local`.

`make test-auth` runs a quick smoke test against the running backends.

## OpenAPI

Swagger UI is available at [localhost:8081/swagger-ui.html](http://localhost:8081/swagger-ui.html) and [localhost:8082/swagger-ui.html](http://localhost:8082/swagger-ui.html). Like everything else it requires login.

The Angular API clients are generated from these specs with `make generate-api`.

## Deployment

The backends run as **Azure Container Apps**, the frontend as an **Azure Static Web App**. Deployment happens via GitHub Actions on every push to `main`; Dependabot keeps dependencies up to date.

I also deployed the app to the **OpenShift Developer Sandbox** for practice. The sandbox has since expired, but the manifests in [`k8s/`](k8s/) and the [workflow](.github/workflows/deploy-openshift.yml) are kept for reference.
