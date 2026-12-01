# Roda TODOS os cenários E2E do login contra o Firebase Auth Emulator
# (local, descartável): nenhuma chamada chega ao Firebase real.
# Uso: .\tool\e2e_login_emulator.ps1
# Requer: firebase-tools (npm i -g firebase-tools), Java e patrol_cli.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

foreach ($cmd in 'firebase', 'java') {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        Write-Error "'$cmd' não encontrado. Veja docs/testes/cenarios-login.md."
    }
}

# Sobe o emulador de Auth, executa o script interno e derruba o emulador.
# O projectId é o mesmo do app (singleProjectMode em firebase.json); o
# emulador não acessa o projeto real.
firebase emulators:exec --only auth --project shopflow-f6589 `
    'powershell -NoProfile -ExecutionPolicy Bypass -File tool/e2e_login_emulator_run.ps1'
exit $LASTEXITCODE
