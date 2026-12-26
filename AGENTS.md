# Regras de app-b2b para agentes

Leia `docs/entrega/REGRAS.md` antes de começar. Aqui ficam só as regras deste projeto, e elas prevalecem.

Responda sempre em português do Brasil, com frases curtas e sem jargão. Use pronomes neutros para a pessoa responsável pelo projeto.

## Projeto
- App Flutter da força de vendas B2B da Social Distribuidora (pacote `app_jspecas`), usado por vendedores e supervisores para clientes, pedidos, orçamentos e visitas.
- `lib/core/`: configuração transversal (Dio, `go_router`, Firebase, Sentry, checkout). `lib/modules/<feature>/`: uma fatia por feature, com `data/`, `domain/` e `presentation/` (BLoC). DI com `get_it` em `lib/injection_container.dart`.
- A API fica no repositório irmão `monorepo-b2b`, em `apps/api` (NestJS). Mudança de contrato da API é feita lá, não contornada aqui.
- Flavors `development`, `staging` e `production`, configurados só por `--dart-define`.

## Só com autorização explícita da pessoa responsável, para aquela ação
- Merge, push, PR, build de release ou publicação nas lojas (Play Store e App Store).
- Rodar o app contra a API ou o Sankhya de produção. Um ok anterior não vale para outra ação.
- Apagar dados, arquivos ou imagens que não foram criados na própria tarefa: liste e pergunte antes.

## Proibido
- Trabalhar fora de `alfredo-maia/*` no GitHub. A organização `Social-Distribuidora` não é alterada.
- Abrir, exibir ou gravar no git senhas, tokens, `.env` e valores passados por `--dart-define`.
- Chamar o Sankhya direto do app: tudo passa pela API do `monorepo-b2b`.

## Código
- Siga o modelo dos módulos existentes: nova feature em `lib/modules/<feature>/`, com a DI registrada em `lib/injection_container.dart`.
- Imports ordenados (`import_sorter`, rodado pelo pre-commit de `scripts/install-hooks.bash`).
- Nunca enfraqueça, pule ou apague um teste para passar. Mudança de comportamento precisa de teste que falhe antes e passe depois.
- Não reinstale pacotes e não crie worktree sem pedido.

## Entrega
- Uma etapa por branch e por PR, com o PR para `main`. Existe também o workflow `pr_homolog_to_main.yml`, que abre o PR `homolog → main` quando há push em `homolog`.
- O contrato de entrega está em `docs/specs/CONTRATO.md`: critérios `CA-NN` com prova na SPEC. Escreva a SPEC antes do código.
- Tela nova ou alterada: rodar no emulador ou aparelho e conferir claro e escuro.

## Verificação
- `flutter analyze` sem erros novos.
- `flutter test` (testes em `test/`).
- Build de conferência: `python3 scripts/build_app.py development apk <x.y.z+n>`.

## Revisão
- Quem implementa não aprova o próprio trabalho. Quem revisa não altera o código.
- O parecer vale para o SHA revisado. Código novo invalida o parecer.
- Separe o que passou, o que falhou e o que não foi executado. Não afirme teste ou leitura sem evidência.
