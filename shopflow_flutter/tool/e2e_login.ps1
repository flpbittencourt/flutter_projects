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

$firebaseFile = 'config/firebase.web.json'
if (-not (Test-Path $firebaseFile)) {
    Write-Error "$firebaseFile não encontrado. Copie config/firebase.web.example.json e preencha (veja docs/seguranca/chaves-de-api.md)."
}

# Junta a configuração do Firebase com as credenciais do usuário de teste em
# um arquivo temporário (dentro de .dart_tool/, ignorado pelo git).
$merged = @{}
(Get-Content $firebaseFile -Raw | ConvertFrom-Json).PSObject.Properties |
    ForEach-Object { $merged[$_.Name] = $_.Value }
$envFile = 'patrol_test/e2e.env.json'
if (Test-Path $envFile) {
    (Get-Content $envFile -Raw | ConvertFrom-Json).PSObject.Properties |
        ForEach-Object { $merged[$_.Name] = $_.Value }
} else {
    Write-Warning "$envFile não encontrado: os cenários 6 e 7 (usuário real) serão pulados."
    Write-Warning 'Copie patrol_test/e2e.env.example.json para esse arquivo e preencha.'
}
New-Item -ItemType Directory -Force .dart_tool | Out-Null
$mergedFile = '.dart_tool/e2e.merged.env.json'
# UTF-8 sem BOM: o --dart-define-from-file não aceita BOM.
[IO.File]::WriteAllText((Join-Path $root $mergedFile), ($merged | ConvertTo-Json))

try {
    & patrol test --device chrome -t patrol_test/login_test.dart "--dart-define-from-file=$mergedFile"
    $code = $LASTEXITCODE
} finally {
    Remove-Item -Force $mergedFile -ErrorAction SilentlyContinue
}
exit $code
