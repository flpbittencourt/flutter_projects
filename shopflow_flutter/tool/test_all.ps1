# Executa os testes de todos os pacotes do workspace (Windows/PowerShell).
# Roda: testes de unidade/widget de cada pacote, testes do hook de pre-commit
# e os cenarios E2E do login (Patrol, contra o Firebase Auth Emulator).
# Uso: .\tool\test_all.ps1 [-Coverage] [-SkipE2E]
#   -SkipE2E  pula o E2E (o CI ja o roda em um job proprio)
param([switch]$Coverage, [switch]$SkipE2E)

$root = Split-Path -Parent $PSScriptRoot
$dirs = @($root) +
  (Get-ChildItem "$root\packages", "$root\features" -Directory -ErrorAction SilentlyContinue |
    ForEach-Object { $_.FullName })

$failed = $false
foreach ($dir in $dirs) {
  if (-not ((Test-Path "$dir\pubspec.yaml") -and (Test-Path "$dir\test"))) { continue }
  Write-Host "> Testando $dir" -ForegroundColor Cyan
  Push-Location $dir
  if ($Coverage) { flutter test --coverage } else { flutter test }
  if ($LASTEXITCODE -ne 0) { $failed = $true }
  Pop-Location
}

# Hook de pre-commit (bloqueio de segredos). Usa o bash do Git for Windows
# (o bash.exe do System32 e o do WSL, que nao enxerga este ambiente).
$git = Get-Command git -ErrorAction SilentlyContinue
$gitBash = if ($git) { Join-Path (Split-Path (Split-Path $git.Source)) 'bin\bash.exe' }
if ($gitBash -and (Test-Path $gitBash)) {
  & $gitBash "$root/tool/test_pre_commit.sh"
  if ($LASTEXITCODE -ne 0) { $failed = $true }
} else {
  Write-Warning 'Git Bash nao encontrado: testes do hook de pre-commit pulados.'
}

# E2E do login (Patrol + Firebase Auth Emulator). Requer firebase-tools, Java
# e patrol_cli (docs/testes/cenarios-login.md).
if ($SkipE2E) {
  Write-Host '> E2E do login pulado (-SkipE2E)' -ForegroundColor Yellow
} else {
  Write-Host '> E2E do login (Patrol + Auth Emulator)' -ForegroundColor Cyan
  & powershell -NoProfile -ExecutionPolicy Bypass -File "$root\tool\e2e_login_emulator.ps1"
  if ($LASTEXITCODE -ne 0) { $failed = $true }
}

if ($failed) { exit 1 }
