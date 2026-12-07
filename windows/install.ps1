# Instala o zapdesk no Windows: copia para %LOCALAPPDATA%\zapdesk, cria zapdesk.cmd, poe no PATH do usuario
# e roda o setup do app.  Uso:  powershell -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = 'Stop'
$dest = Join-Path $env:LOCALAPPDATA 'zapdesk'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'zapdesk.ps1') $dest -Force

# wrapper .cmd: chama "zapdesk" do cmd, PowerShell ou Windows Terminal sem mexer na ExecutionPolicy
$cmd = "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0zapdesk.ps1`" %*`r`n"
Set-Content -Path (Join-Path $dest 'zapdesk.cmd') -Value $cmd -Encoding ASCII

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $userPath) { $userPath = '' }
if (($userPath -split ';') -notcontains $dest) {
  [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ";$dest").TrimStart(';'), 'User')
  Write-Output 'PATH do usuario atualizado (vale em terminais novos).'
}
Write-Output "comando instalado: $dest\zapdesk.cmd"
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dest 'zapdesk.ps1') setup
