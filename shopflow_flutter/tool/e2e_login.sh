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

ENV_FILE="patrol_test/e2e.env.json"
ARGS=(test --device chrome -t patrol_test/login_test.dart)
if [[ -f "$ENV_FILE" ]]; then
  ARGS+=("--dart-define-from-file=$ENV_FILE")
else
  echo "Aviso: $ENV_FILE não encontrado; os cenários 6 e 7 (usuário real) serão pulados." >&2
  echo "Copie patrol_test/e2e.env.example.json para esse arquivo e preencha." >&2
fi

"$PATROL" "${ARGS[@]}"
