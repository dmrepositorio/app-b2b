# App Força de Vendas (Flutter)

Projeto original **`app-forca-vendas-main`** (`app_jspecas`).

## Pré-requisitos

- Flutter 3.24+ (ver `Dockerfile` do projeto)
- Acesso SSH ao GitHub **`jspecas-labs/*`** (deps privadas no `pubspec.yaml`)
- API Laravel rodando (`../api-forca-vendas` na porta **8000**)

## Rodar local

API na porta **8000** (`../scripts/dev-forca-vendas-api.sh` ou `dev-forca-vendas.sh`).

**Android (USB)** — com celular conectado, o script faz `adb reverse` e usa a API em `127.0.0.1:8000`:

```bash
./scripts/dev-forca-vendas.sh
# ou só o app (API já rodando):
FV_DEVICE=android ./scripts/dev-forca-vendas-app.sh
```

**iOS (iPhone USB)** — Flutter, **sem Metro**. Mesma Wi‑Fi. API pelo IP LAN, nunca `127.0.0.1`. Runbook: `desenvolvimento/social distribuidora/operations/b2b-app-ios.md`.

```bash
FV_DEVICE=ios FV_API_TARGET=prod FV_AUTO_RELOAD=0 ./scripts/dev-forca-vendas-app.sh
# ou API Nest local :8001
FV_DEVICE=ios FV_API_TARGET=local FV_AUTO_RELOAD=0 ./scripts/dev-forca-vendas-app.sh
```

**Chrome:**

```bash
FV_DEVICE=chrome ./scripts/dev-forca-vendas-app.sh
```

Manual:

```bash
cd app-forca-vendas
flutter pub get
flutter run -d <device_id> \
  --flavor development \
  --target lib/main_development.dart \
  --dart-define=API_URL=http://192.168.1.46:8000/api \
  --dart-define=API_KEY=dev-local-key \
  --dart-define=APP_SECRET=local-dev-secret \
  --dart-define=APP_FLAVOR=development
```

> O IP acima é o da máquina de desenvolvimento na rede local (`192.168.1.46`).
> Mudou de rede? Descubra o novo com `hostname -I` e troque no comando — a API
> já escuta em `0.0.0.0`, então não precisa mexer nela.
>
> Antes era `127.0.0.1` com `adb reverse tcp:8000 tcp:8000`, que caía toda vez
> que o cabo saía ou o adb reiniciava, e o app ficava sem acessar a API sem
> dizer o motivo. Pelo IP da rede não há túnel para cair — só é preciso o
> celular estar no mesmo Wi-Fi.

## Web build (Docker)

Ver `Dockerfile` e `scripts/server.sh` — build Flutter web com `--dart-define` de API.
