@AGENTS.md

# CLAUDE.md

A API usada pelo app fica no repositório irmão `../monorepo-b2b` (`apps/api`). Detalhes na seção "Projeto" abaixo.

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

# Projeto: App B2B (Força de Vendas)

App Flutter da **Social Distribuidora** para a força de vendas B2B (pacote `app_jspecas`). Este repositório contém **só o app**.

- **API:** fica no repositório irmão `../monorepo-b2b`, em `apps/api` (NestJS). Ela é uma fachada sobre o ERP Sankhya (MGE): quase todo endpoint repassa para o Sankhya pelo módulo `erp-gateway`. A API antiga em Laravel (`api-forca-vendas`) foi substituída; o que já foi portado está em `../monorepo-b2b/MIGRACAO.md`.
- **Repositórios:** o trabalho é feito em `alfredo-maia/app-b2b` e `alfredo-maia/monorepo-b2b`. Os repositórios de mesmo nome na organização `Social-Distribuidora` não são alterados.
- **Memória:** ai-memory, projeto `b2b_dm` (o mesmo do monorepo), configurado no `.ai-memory.toml` local.

## Rodar o app

O app é configurado só por `--dart-define` (nenhuma configuração versionada). Cada flavor tem seu ponto de entrada `lib/main_<flavor>.dart`:

```bash
flutter pub get
flutter run -d <device_id> \
  --target lib/main_development.dart \
  --dart-define=API_URL=<url da API>/api \
  --dart-define=API_KEY=<chave> \
  --dart-define=APP_SECRET=<segredo> \
  --dart-define=APP_FLAVOR=development
flutter analyze
flutter test
python3 scripts/build_app.py <development|staging|production> <apk|aab> <x.y.z+n>   # builds de release
```

Flavors: `development`, `staging` e `production`, cada um com seu `main_*.dart` e `firebase_options_*.dart`. O hook de pre-commit (`scripts/install-hooks.bash`) roda o `import_sorter`: mantenha os imports ordenados.

iOS = Flutter (não Metro). Runbook: `desenvolvimento/social distribuidora/operations/b2b-app-ios.md`.

Para subir a API localmente, siga o README do `../monorepo-b2b`. Autenticação: `X-API-KEY` + `Authorization: Bearer <token>`.

## Arquitetura — Clean Architecture + BLoC (`lib/`)

- `lib/core/` — transversal: configuração do Dio, rotas (`go_router`), Firebase, Sentry, checkout, mensageria. A URL da API vem de `lib/core/config/environment_config.dart`.
- `lib/modules/<feature>/` — cada feature é uma fatia independente com `data/` (datasources, models, repositories), `domain/` (entities, repositories, usecases) e `presentation/` (bloc, pages, widgets). Alguns módulos (ex.: `order/`) têm submódulos.
- **Injeção de dependência** com `get_it`. Cada módulo expõe um `*_dependency_injection.dart`, registrado em `lib/injection_container.dart` (`injectDependecies()`), chamado na inicialização de cada `main_*.dart`. Ao criar uma feature, siga o modelo dos módulos e registre a DI dela ali.
- Estado com `flutter_bloc`; navegação com `go_router`.

### Dependências privadas (jspecas)

O `pubspec.yaml` referencia pacotes privados `jspecas-labs/*` por caminho local em `packages/` (`contentful_api`, `jslabs_theme`, `checkout`). Sem acesso SSH a esses repositórios, usam-se stubs locais.

## Convenções

- Código, comentários, mensagens de commit e documentação em **português (pt-BR)**.
- Commits no padrão Conventional Commits (`feat:`, `fix:`, `chore:`…).
- Ramos: uma branch por entrega, com PR para `main`. Um push em `homolog` abre automaticamente o PR `homolog → main` (`.github/workflows/pr_homolog_to_main.yml`).
- Nunca versionar `.env` nem chaves passadas por `--dart-define`.
