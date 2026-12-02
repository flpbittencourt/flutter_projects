#!/usr/bin/env bash
# Testa o hook .githooks/pre-commit (bloqueio de segredos) em repositórios
# temporários, sem tocar no repositório real.
# Uso: bash tool/test_pre_commit.sh
#
# Os valores "secretos" abaixo são FICTÍCIOS e montados em tempo de execução,
# para que este arquivo não seja confundido com um segredo pelos scanners.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="$(git -C "$ROOT" rev-parse --show-toplevel 2>/dev/null || true)"
HOOK="$REPO/.githooks/pre-commit"
if [[ -z "$REPO" || ! -f "$HOOK" ]]; then
  echo "Hook .githooks/pre-commit não encontrado: testes do hook pulados."
  exit 0
fi

fake_google="AI""za""SyD""x7Kq2LmN9pR4tV8wZ1bC6fH3jQ5sU0yE"
fake_github="gh""p_""$(printf 'a1B2c3D4e5%.0s' 1 2 3 4)"
fake_private="-----BEGIN ""RSA PRIVATE"" KEY-----"
fake_recaptcha="6""L""cFAKE""$(printf 'k3yT0nly4T3st%.0s' 1 2)""abcdefg"
if [[ ${#fake_google} -ne 39 ]]; then
  echo "Valor de teste mal formado (${#fake_google} caracteres)." >&2
  exit 1
fi

passed=0
failed=0
TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

new_repo() {
  local dir="$TMP_ROOT/repo$((passed + failed))"
  mkdir -p "$dir"
  git -C "$dir" init -q
  git -C "$dir" config user.email "teste@example.com"
  git -C "$dir" config user.name "teste"
  git -C "$dir" config core.autocrlf false
  echo "$dir"
}

# expect <nome> <0=permitido|1=bloqueado> <diretório do repositório>
expect() {
  local name="$1" expected="$2" dir="$3" output code
  output="$(cd "$dir" && bash "$HOOK" 2>&1)"
  code=$?
  [[ $code -ne 0 ]] && code=1
  if [[ $code -eq $expected ]]; then
    passed=$((passed + 1))
    echo "  ✓ $name"
  else
    failed=$((failed + 1))
    echo "  ✗ $name (esperado: $expected, obtido: $code)"
    echo "$output" | sed 's/^/      /'
  fi
  # O valor fictício nunca deve aparecer inteiro na saída do hook.
  if grep -qF -- "$fake_google" <<<"$output"; then
    failed=$((failed + 1))
    echo "  ✗ $name: a saída do hook exibiu o valor da chave"
  fi
}

echo "▶ Testando o hook de pre-commit"

dir="$(new_repo)"
echo "void main() {}" > "$dir/main.dart"
git -C "$dir" add main.dart
expect "permite código sem segredos" 0 "$dir"

dir="$(new_repo)"
echo "const k = '$fake_google';" > "$dir/main.dart"
git -C "$dir" add main.dart
expect "bloqueia chave de API do Google/Firebase" 1 "$dir"

dir="$(new_repo)"
echo "token: $fake_github" > "$dir/ci.yml"
git -C "$dir" add ci.yml
expect "bloqueia token do GitHub" 1 "$dir"

dir="$(new_repo)"
printf '%s\nabc\n' "$fake_private" > "$dir/id_rsa.txt"
git -C "$dir" add id_rsa.txt
expect "bloqueia chave privada" 1 "$dir"

dir="$(new_repo)"
echo "const recaptcha = '$fake_recaptcha';" > "$dir/app_check.dart"
git -C "$dir" add app_check.dart
expect "bloqueia chave do reCAPTCHA (site ou secret)" 1 "$dir"

dir="$(new_repo)"
mkdir -p "$dir/config"
echo "{}" > "$dir/config/firebase.web.json"
git -C "$dir" add -f config/firebase.web.json
expect "bloqueia config local, mesmo vazio e com git add -f" 1 "$dir"

dir="$(new_repo)"
mkdir -p "$dir/config"
echo '{"FIREBASE_API_KEY": "cole-aqui"}' > "$dir/config/firebase.web.example.json"
git -C "$dir" add config/firebase.web.example.json
expect "permite o modelo config/*.example.json" 0 "$dir"

dir="$(new_repo)"
echo "SENHA=123" > "$dir/.env"
git -C "$dir" add -f .env
expect "bloqueia arquivo .env" 1 "$dir"

dir="$(new_repo)"
echo "chave" > "$dir/upload.jks"
git -C "$dir" add -f upload.jks
expect "bloqueia keystore (.jks)" 1 "$dir"

# Situação real deste projeto: remover uma chave que já estava no histórico
# deve ser permitido (só linhas adicionadas são verificadas).
dir="$(new_repo)"
printf "const a = 1;\nconst k = '%s';\n" "$fake_google" > "$dir/old.dart"
git -C "$dir" add old.dart
git -C "$dir" commit -q -m "antigo"
echo "const a = 1;" > "$dir/old.dart"
git -C "$dir" add old.dart
expect "permite remover uma chave que já estava no histórico" 0 "$dir"

echo "  $passed passaram, $failed falharam"
[[ $failed -eq 0 ]]
