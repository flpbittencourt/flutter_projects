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

if ($failed) { exit 1 }
