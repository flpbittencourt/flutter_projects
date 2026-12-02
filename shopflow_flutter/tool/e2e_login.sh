#!/usr/bin/env bash
# Executa os cenários E2E do login (docs/testes/cenarios-login.md).
# Uso: bash tool/e2e_login.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# O patrol_cli é instalado em ~/.pub-cache/bin (Linux/macOS) ou
# %LOCALAPPDATA%\Pub\Cache\bin (Windows).
export PATH="$PATH:$HOME/.pub-cache/bin:${LOCALAPPDATA:-}/Pub/Cache/bin"
PATROL="patrol"
command -v patrol >/dev/null 2>&1 || PATROL="patrol.bat"
if ! command -v "$PATROL" >/dev/null 2>&1; then
  echo "patrol_cli não encontrado. Instale com: dart pub global activate patrol_cli" >&2
  exit 1
fi

command -v jq >/dev/null 2>&1 || { echo "jq não encontrado (necessário para montar a configuração)." >&2; exit 1; }

FIREBASE_FILE="config/firebase.web.json"
if [[ ! -f "$FIREBASE_FILE" ]]; then
  echo "$FIREBASE_FILE não encontrado. Copie config/firebase.web.example.json e preencha" >&2
  echo "(veja docs/seguranca/chaves-de-api.md)." >&2
  exit 1
fi

ENV_FILE="patrol_test/e2e.env.json"
# Junta a configuração do Firebase com as credenciais do usuário de teste em
# um arquivo temporário (dentro de .dart_tool/, ignorado pelo git).
MERGED=".dart_tool/e2e.merged.env.json"
mkdir -p .dart_tool
if [[ -f "$ENV_FILE" ]]; then
  jq -s '.[0] * .[1]' "$FIREBASE_FILE" "$ENV_FILE" > "$MERGED"
else
  cp "$FIREBASE_FILE" "$MERGED"
  echo "Aviso: $ENV_FILE não encontrado; os cenários 6 e 7 (usuário real) serão pulados." >&2
  echo "Copie patrol_test/e2e.env.example.json para esse arquivo e preencha." >&2
fi
trap 'rm -f "$MERGED"' EXIT
ARGS=(test --device chrome -t patrol_test/login_test.dart "--dart-define-from-file=$MERGED")

"$PATROL" "${ARGS[@]}"
