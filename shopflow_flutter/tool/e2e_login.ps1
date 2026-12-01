# Executa os cenários E2E do login (docs/testes/cenarios-login.md).
# Uso: .\tool\e2e_login.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# O patrol_cli é instalado em %LOCALAPPDATA%\Pub\Cache\bin.
$pubBin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'
if ($env:Path -notlike "*$pubBin*") { $env:Path += ";$pubBin" }

if (-not (Get-Command patrol -ErrorAction SilentlyContinue)) {
    Write-Error 'patrol_cli não encontrado. Instale com: dart pub global activate patrol_cli'
}

$envFile = 'patrol_test/e2e.env.json'
$patrolArgs = @('test', '--device', 'chrome', '-t', 'patrol_test/login_test.dart')
if (Test-Path $envFile) {
    $patrolArgs += "--dart-define-from-file=$envFile"
} else {
    Write-Warning "$envFile não encontrado: os cenários 6 e 7 (usuário real) serão pulados."
    Write-Warning 'Copie patrol_test/e2e.env.example.json para esse arquivo e preencha.'
}

& patrol @patrolArgs
exit $LASTEXITCODE
