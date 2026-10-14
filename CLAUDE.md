# CLAUDE.md

A APi usada no projeto esta em /social/b2b

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.

---

# Project: Força de Vendas

Local monorepo for **Força de Vendas** (B2B sales), a two-part system:

- `api-forca-vendas/` — Laravel 10 / PHP 8.2+ REST API. It is a **façade over the Sankhya ERP (MGE)**; it holds almost no business data of its own (SQLite is used only for sessions/cache/migrations). Nearly every endpoint proxies to Sankhya.
- `app-forca-vendas/` — Flutter B2B app (`app_jspecas`, "JS Peças" auto-parts ordering). Talks to the Laravel API.

The repo root adds Docker Compose orchestration and dev scripts that tie the two together.

## Running the stack

The dev scripts are the intended entry points (they create `.env`, the SQLite file, run the Sankhya login, and wire up `adb reverse`). Prefer them over raw `docker`/`flutter` commands.

```bash
# API only, via Docker Compose (SQLite + healthcheck)
./scripts/compose-forca-vendas.sh up -d --build
./scripts/compose-forca-vendas.sh logs -f api
./scripts/compose-forca-vendas.sh down

# API + Flutter app together (Android USB or Chrome)
./scripts/dev-forca-vendas.sh
FV_DEVICE=android ./scripts/dev-forca-vendas-app.sh   # app only, API already up
FV_DEVICE=ios FV_API_TARGET=prod FV_AUTO_RELOAD=0 ./scripts/dev-forca-vendas-app.sh
FV_DEVICE=chrome  ./scripts/dev-forca-vendas-app.sh
```

iOS = Flutter (não Metro). Runbook: `desenvolvimento/social distribuidora/operations/b2b-app-ios.md`.

Before running, copy `api-forca-vendas/.env.example` → `.env` and set `API_SANKHYA_URL`, `SANKHYA_USERNAME`, `SANKHYA_PASSWORD`, and `API_KEY=dev-local-key`. Env vars: `FV_API_PORT` (default **8000**), `FV_API_KEY` (default `dev-local-key`).

Smoke test: `curl -sf -H "X-API-KEY: dev-local-key" http://127.0.0.1:8000/api/regions`

### API (manual)

```bash
cd api-forca-vendas
composer install
php artisan migrate
php artisan serve --host=127.0.0.1 --port=8000
./vendor/bin/pint                        # format/lint
php artisan test                         # PHPUnit (Feature + Unit)
php artisan test --filter ProfileTest    # single test
```

### App (manual)

The Flutter app is configured entirely through `--dart-define` (no committed config). Run against a build flavor via its `main_<flavor>.dart` entry point:

```bash
cd app-forca-vendas
flutter pub get
flutter run -d <device_id> \
  --target lib/main_development.dart \
  --dart-define=API_URL=http://192.168.1.46:8000/api \
  --dart-define=API_KEY=dev-local-key \
  --dart-define=APP_SECRET=local-dev-secret \
  --dart-define=APP_FLAVOR=development
flutter analyze
flutter test
python3 scripts/build_app.py <development|staging|production> <apk|aab> <x.y.z+n>   # release builds
```

Flavors are `development` / `staging` / `production`, each with its own `main_*.dart` and `firebase_options_*.dart`. The pre-commit hook (`scripts/install-hooks.bash`) runs `import_sorter`, so keep imports sorted.

## Architecture

### API — Sankhya proxy (`api-forca-vendas/app/`)

Request flow: **Route → Controller → `Http/Services/*Service` → Sankhya (MGE) → `Repositories/*` map response → DTO/DataModel back to app.**

- `Http/Services/` is the core. `RequestService` (legacy, being migrated) and `SankhyaHttpService` handle the raw MGE JSON-service calls (e.g. `CRUDServiceProvider.loadRecords`, `MobileLoginSP.login`). Domain services (`ProductService`, `OrderService`, `CustomerService`, …) build the Sankhya payloads. `ApiFragaService`, `ApiCheckoutService`/`PaymentService` (FixPay gateway), and `NeppoMessageService` integrate other external systems.
- `Repositories/<Domain>/` translate Sankhya's column-oriented responses into `Models/Sankhya/*` and `DataModel/*` objects.
- `Http/Middleware/` gates every route. Note the several distinct auth schemes: `AuthApi` (Basic auth for token generation), `AuthToken`/`UserAuth` (bearer/JWT), `AppkeyAndToken`, `LDAPAuth`. `CacheMiddleware` powers the `cache:<minutes>` route middleware used heavily in `routes/api.php`.
- **Sankhya session**: the MGE session id is fetched at startup via `RequestService::getSessionId(...)` and stored in the cache under `BearerToken` (see `docker/forca-vendas/api/entrypoint.sh` and `scripts/dev-forca-vendas.sh`). If Sankhya calls start failing with auth errors, this cached token is the first thing to check.
- Routes: `routes/api.php` is the v1 surface (grouped by domain: products, orders, customers, checkout, shipping, …); `routes/api-v2.php` (mounted under `/v2`) is the newer product/order surface. Both require `UserAuth`.

### App — Clean Architecture + BLoC (`app-forca-vendas/lib/`)

- `lib/core/` — cross-cutting: Dio config, routing (`go_router`), Firebase, Sentry, checkout, messenger.
- `lib/modules/<feature>/` — each feature is a self-contained slice with `data/` (datasources, models, repositories), `domain/` (entities, repositories, usecases), and `presentation/` (bloc, pages, widgets). Some modules (e.g. `order/`) nest sub-modules.
- **Dependency injection** uses `get_it`. Each module exposes a `*_dependency_injection.dart` registered from `lib/injection_container.dart` (`injectDependecies()`), called at startup in each `main_*.dart`. When adding a feature, follow the module template and register its DI class there.
- State management is `flutter_bloc`; navigation is `go_router`.

### Private dependencies (jspecas)

`pubspec.yaml` references private `jspecas-labs/*` packages via local paths under `app-forca-vendas/packages/` (`contentful_api`, `jslabs_theme`, `checkout`). Without SSH access to those repos, local stubs are used. Regenerate with:

```bash
python3 scripts/generate-jspecas-local-stubs.py
python3 scripts/patch-jspecas-stubs-fat.py
```

## Conventions

- Code, comments, commit messages, and route/README docs are in **Portuguese (pt-BR)**. Match that.
- Commit style is Conventional Commits (`feat:`, `chore:`, …). PRs target `develop`; see `.github/pull_request_template.md`.
- Never commit `.env`. The API `.env` carries Sankhya + gateway credentials.
