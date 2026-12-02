#!/usr/bin/env bash
# Executa os testes de todos os pacotes do workspace (app, packages/*, features/*).
# Uso: bash tool/test_all.sh [--coverage]
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COVERAGE_FLAG=""
[[ "${1:-}" == "--coverage" ]] && COVERAGE_FLAG="--coverage"

status=0
for dir in "$ROOT" "$ROOT"/packages/* "$ROOT"/features/*; do
  [[ -f "$dir/pubspec.yaml" && -d "$dir/test" ]] || continue
  label="${dir#"$ROOT"}"
  echo "▶ Testando ${label:-/ (app shell)}"
  (cd "$dir" && flutter test $COVERAGE_FLAG) || status=1
done

# Hook de pre-commit (bloqueio de segredos), em repositórios temporários.
bash "$ROOT/tool/test_pre_commit.sh" || status=1

if [[ -n "$COVERAGE_FLAG" ]]; then
  # Soma linhas encontradas (LF) e cobertas (LH) de todos os lcov.info.
  find "$ROOT" -path '*/coverage/lcov.info' -not -path '*/.dart_tool/*' \
    -exec cat {} + |
    awk -F: '/^LF:/{lf+=$2} /^LH:/{lh+=$2}
      END { if (lf > 0) printf "Total coverage: %.2f%%\n", lh * 100 / lf }'
fi

exit $status
