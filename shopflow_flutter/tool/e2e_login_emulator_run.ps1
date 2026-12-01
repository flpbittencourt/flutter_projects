# Script interno de tool/e2e_login_emulator.ps1 (roda com o emulador no ar).
# 1) cria o usuário de teste no emulador; 2) roda os cenários do patrol.
$ErrorActionPreference = 'Stop'
$envFile = 'patrol_test/e2e.emulator.env.json'
$cfg = Get-Content $envFile -Raw | ConvertFrom-Json

# A API REST do emulador aceita qualquer chave.
$signUp = "http://$($cfg.AUTH_EMULATOR_HOST)/identitytoolkit.googleapis.com/v1/accounts:signUp?key=emulator"
$body = @{ email = $cfg.E2E_EMAIL; password = $cfg.E2E_PASSWORD; returnSecureToken = $true } |
    ConvertTo-Json
Invoke-RestMethod -Method Post -Uri $signUp -ContentType 'application/json' -Body $body | Out-Null
Write-Host "Usuário de teste criado no emulador: $($cfg.E2E_EMAIL)"

$pubBin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'
if ($env:Path -notlike "*$pubBin*") { $env:Path += ";$pubBin" }

& patrol test --device chrome -t patrol_test/login_test.dart "--dart-define-from-file=$envFile"
exit $LASTEXITCODE
