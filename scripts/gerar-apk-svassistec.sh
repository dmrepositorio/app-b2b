#!/usr/bin/env bash
# Gera o APK da SV Assistec.
# A chave de assinatura fica fora do git: sem ela, quem já instalou não atualiza.
set -euo pipefail
cd "$(dirname "$0")/.."
I="$(cd ../instancias/svassistec && pwd)"
F="${B2B_FERRAMENTAS:-$HOME/ferramentas}"
export PATH="$F/flutter/bin:$PATH" ANDROID_HOME="$F/android-sdk" JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export ANDROID_KEY_PROPERTIES="$I/app/key.properties"
[[ -f "$ANDROID_KEY_PROPERTIES" ]] || { echo "Falta $ANDROID_KEY_PROPERTIES" >&2; exit 1; }
# Servidor compartilhado: menos memória e nenhum processo do Gradle sobrando.
export GRADLE_OPTS="-Dorg.gradle.daemon=false -Dorg.gradle.workers.max=2 -Dorg.gradle.jvmargs=-Xmx3g -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process"
valor() { sed -n "s/^$1=//p" "$I/.env" | head -1; }
umask 077
DEF="$(mktemp --suffix=.json)"; trap 'rm -f "$DEF"' EXIT
API_KEY="$(valor API_KEY)" APP_SECRET="$(valor APP_SECRET)" DOMINIO="$(valor DOMINIO)" python3 - >"$DEF" <<'PY'
import json, os
e = os.environ
assert e['API_KEY'] and e['APP_SECRET'] and e['DOMINIO'], 'Falta valor no .env da instância'
print(json.dumps({
    'API_URL': f"https://api-{e['DOMINIO']}/api",
    'FOTOS_URL': 'https://s3.vendarapida.cloud/produtos/svassistec/Img_Produtos',
    'API_KEY': e['API_KEY'], 'APP_SECRET': e['APP_SECRET'], 'APP_FLAVOR': 'production',
    'MARCA_NOME': 'SV Assistec', 'MARCA_NOME_COMPLETO': 'SV Assistec Empilhadeiras',
    'MARCA_FRASE': 'Equipamentos de movimentação', 'MARCA_RAMO': 'Empilhadeiras',
    'MARCA_CHAMADA': 'Carteira de clientes, visitas e pedidos em um só lugar.', 'MARCA_IMAGEM': 'assets/images/svassistec_mark.png',
    'MARCA_TELEFONE': '(16) 3237-3134', 'MARCA_WHATSAPP': '551632373134',
    'COR_PRIMARIA': '0xFFE8233A', 'COR_PRIMARIA_ESCURA': '0xFFC01A2E',
    'COR_PRIMARIA_FUNDO': '0xFFFCE4E7', 'COR_PRIMARIA_SUAVE': '0xFFF4A3AD', 'COR_ESCURA': '0xFF132B4B',
}))
PY
flutter build apk --release --flavor svassistec --target lib/main_development.dart \
  --target-platform android-arm,android-arm64 \
  --build-name="${VERSAO:-1.0.0}" --build-number="$(($(date +%s) / 60))" --dart-define-from-file="$DEF"
echo "APK: $PWD/build/app/outputs/flutter-apk/app-svassistec-release.apk"
