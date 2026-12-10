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

# O app de teste sobe na porta fixa do web_dev_config.yaml. Um `flutter` órfão
# de uma execução anterior seguraria a porta e derrubaria esta com "Failed to
# bind web development server": melhor falhar já, com a causa clara.
$port = 5050
function Get-PatrolOrphan {
    Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
        ForEach-Object {
            $proc = Get-CimInstance Win32_Process -Filter "ProcessId=$($_.OwningProcess)"
            # Só considera processos iniciados pelo patrol (nunca o `flutter run` do usuário).
            if ($proc.CommandLine -like '*PATROL_TEST_DIRECTORY*') { $proc }
        }
}
if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
    $orphan = @(Get-PatrolOrphan)
    if ($orphan.Count -gt 0) {
        Write-Warning "Porta $port ocupada por um E2E anterior (PID $($orphan[0].ProcessId)); encerrando."
        $orphan | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
        Start-Sleep -Seconds 1
    } else {
        Write-Error "A porta $port está ocupada por outro programa (ex.: um `flutter run` seu). Feche-o e rode de novo."
    }
}

$pubBin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'
if ($env:Path -notlike "*$pubBin*") { $env:Path += ";$pubBin" }

& patrol test --device chrome -t patrol_test/login_test.dart "--dart-define-from-file=$envFile"
$code = $LASTEXITCODE

# O patrol pode deixar o `flutter` da web vivo e prender a porta: limpa o que ele iniciou.
Get-PatrolOrphan | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
exit $code
