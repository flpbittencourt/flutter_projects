#!/usr/bin/env bash
# Executa os testes de todos os pacotes do workspace (app, packages/*, features/*).
# Também roda os testes do hook de pre-commit e o E2E do login (Patrol, contra o
# Firebase Auth Emulator).
# Uso: bash tool/test_all.sh [--coverage] [--skip-e2e]
#   --skip-e2e  pula o E2E (o CI já o roda em um job próprio)
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COVERAGE_FLAG=""
SKIP_E2E=0
for arg in "$@"; do
  case "$arg" in
    --coverage) COVERAGE_FLAG="--coverage" ;;
    --skip-e2e) SKIP_E2E=1 ;;
    *) echo "Argumento desconhecido: $arg" >&2; exit 2 ;;
  esac
done

status=0
for dir in "$ROOT" "$ROOT"/packages/* "$ROOT"/features/*; do
  [[ -f "$dir/pubspec.yaml" && -d "$dir/test" ]] || continue
  label="${dir#"$ROOT"}"
  echo "▶ Testando ${label:-/ (app shell)}"
  (cd "$dir" && flutter test $COVERAGE_FLAG) || status=1
done

# Hook de pre-commit (bloqueio de segredos), em repositórios temporários.
bash "$ROOT/tool/test_pre_commit.sh" || status=1

if [[ "$SKIP_E2E" -eq 1 ]]; then
  echo "▶ E2E do login pulado (--skip-e2e)"
else
  echo "▶ E2E do login (Patrol + Auth Emulator)"
  bash "$ROOT/tool/e2e_login_emulator.sh" || status=1
fi

if [[ -n "$COVERAGE_FLAG" ]]; then
  # Soma linhas encontradas (LF) e cobertas (LH) de todos os lcov.info.
  find "$ROOT" -path '*/coverage/lcov.info' -not -path '*/.dart_tool/*' \
    -exec cat {} + |
    awk -F: '/^LF:/{lf+=$2} /^LH:/{lh+=$2}
      END { if (lf > 0) printf "Total coverage: %.2f%%\n", lh * 100 / lf }'
fi

exit $status
