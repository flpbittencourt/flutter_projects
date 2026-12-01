#!/usr/bin/env bash
# Roda TODOS os cenários E2E do login contra o Firebase Auth Emulator
# (local, descartável): nenhuma chamada chega ao Firebase real.
# Uso: bash tool/e2e_login_emulator.sh
# Requer: firebase-tools (npm i -g firebase-tools), Java, patrol_cli e jq.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ "${1:-}" != "--inner" ]]; then
  for cmd in firebase java jq; do
    command -v "$cmd" >/dev/null 2>&1 || {
      echo "'$cmd' não encontrado. Veja docs/testes/cenarios-login.md." >&2
      exit 1
    }
  done
  # Sobe o emulador, roda este script em modo interno e derruba o emulador.
  exec firebase emulators:exec --only auth --project shopflow-f6589 \
    "bash tool/e2e_login_emulator.sh --inner"
fi

# --- modo interno (emulador no ar) ---
ENV_FILE="patrol_test/e2e.emulator.env.json"
HOST="$(jq -r .AUTH_EMULATOR_HOST "$ENV_FILE")"
jq '{email: .E2E_EMAIL, password: .E2E_PASSWORD, returnSecureToken: true}' "$ENV_FILE" |
  curl -sf -X POST -H 'Content-Type: application/json' --data-binary @- \
    "http://$HOST/identitytoolkit.googleapis.com/v1/accounts:signUp?key=emulator" >/dev/null
echo "Usuário de teste criado no emulador: $(jq -r .E2E_EMAIL "$ENV_FILE")"

export PATH="$PATH:$HOME/.pub-cache/bin:${LOCALAPPDATA:-}/Pub/Cache/bin"
PATROL="patrol"
command -v patrol >/dev/null 2>&1 || PATROL="patrol.bat"
EXTRA=()
# No CI (o GitLab define CI=true) não há tela: navegador em modo headless.
if [[ "${CI:-}" == "true" ]]; then EXTRA+=(--web-headless); fi
"$PATROL" test --device chrome -t patrol_test/login_test.dart \
  "--dart-define-from-file=$ENV_FILE" ${EXTRA[@]+"${EXTRA[@]}"}
