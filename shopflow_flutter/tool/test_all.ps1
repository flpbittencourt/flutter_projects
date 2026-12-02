# Executa os testes de todos os pacotes do workspace (Windows/PowerShell).
# Uso: .\tool\test_all.ps1 [-Coverage]
param([switch]$Coverage)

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

if ($failed) { exit 1 }
