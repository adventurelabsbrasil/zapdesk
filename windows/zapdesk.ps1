<#
  zapdesk - WhatsApp Web como app de verdade no Windows (janela propria, barra de tarefas, notificacoes).
  E o proprio WhatsApp Web, instalado como app pelo Google Chrome. Nada de API nao oficial.
  Compativel com Windows PowerShell 5.1 e PowerShell 7+.
#>
$ErrorActionPreference = 'Stop'

$Version   = '1.0.0'
$AppId     = 'hnpfjngllnobngcgfapefoaidbinmjnm'   # id do app WhatsApp Web no Chrome (igual em toda maquina)
$ChromeDir = Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data'
$ConfFile  = Join-Path $env:APPDATA 'zapdesk\profile'

function Die([string]$msg) { [Console]::Error.WriteLine("zapdesk: $msg"); exit 1 }

function Show-Usage {
@'
zapdesk - WhatsApp Web como app no Windows.

  zapdesk                              abre o app
  zapdesk setup                        instala/confere o app (passo a passo)
  zapdesk status                       mostra perfil e se o app esta instalado

Rascunho (extra): abre a mensagem ja digitada; voce confere e aperta Enter.
  zapdesk "texto"                      escolhe o contato na tela
  zapdesk -p 51999998888 "texto"       direto na conversa
  Get-Clipboard | zapdesk -p 5199...   texto pela entrada padrao
  zapdesk -c [-p numero]               texto da area de transferencia

Perfis do Chrome:
  zapdesk profiles                     lista os perfis (pasta + nome)
  zapdesk use "Profile 3"              fixa o perfil que tem o WhatsApp

Numero: DDD + numero (55 entra sozinho; celular com 8 digitos ganha o 9).
'@ | Write-Output
}

function Find-Chrome {
  $candidates = @(
    (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
    (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe')
  )
  foreach ($c in $candidates) { if ($c -and (Test-Path $c)) { return $c } }
  Die 'Google Chrome nao encontrado. Instale em https://www.google.com/chrome/'
}

function Get-Profiles {
  $ls = Join-Path $ChromeDir 'Local State'
  if (-not (Test-Path $ls)) { Die "Chrome nunca foi aberto nesta maquina (sem $ChromeDir)" }
  $cache = (Get-Content $ls -Raw -Encoding UTF8 | ConvertFrom-Json).profile.info_cache
  foreach ($p in $cache.PSObject.Properties) { "{0}`t{1}" -f $p.Name, $p.Value.name }
}

function Get-InstalledIn {
  $found = @()
  if (Test-Path $ChromeDir) {
    Get-ChildItem $ChromeDir -Directory -ErrorAction SilentlyContinue |
      Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile*' } |
      ForEach-Object {
        if (Test-Path (Join-Path $_.FullName "Web Applications\Manifest Resources\$AppId")) { $found += $_.Name }
      }
  }
  return ,$found
}

function Get-SavedProfile {
  if ($env:ZAPDESK_PROFILE) { return $env:ZAPDESK_PROFILE }
  if (Test-Path $ConfFile) { return (Get-Content $ConfFile -Raw).Trim() }
  return ''
}

function Get-ZapProfile {
  $saved = Get-SavedProfile
  if ($saved) { return $saved }
  $found = Get-InstalledIn
  if ($found.Count -eq 0) { Die 'o app ainda nao esta instalado. Rode: zapdesk setup' }
  if ($found.Count -gt 1) { Die ("app instalado em mais de um perfil ({0}). Rode: zapdesk use `"<perfil>`"" -f ($found -join ', ')) }
  return $found[0]
}

function Format-Phone([string]$raw) {
  $n = ($raw -replace '[^0-9]', '')
  if ($n.Length -eq 10 -or $n.Length -eq 11) { $n = "55$n" }
  elseif ($n.Length -ne 12 -and $n.Length -ne 13) { Die "numero invalido: '$raw' (use DDD + numero, ex.: 51999998888)" }
  # 55 + DDD + 8 digitos comecando em 6-9 = celular sem o 9 -> insere
  if ($n.Length -eq 12 -and $n.StartsWith('55') -and '6789'.Contains($n.Substring(4, 1))) {
    $n = $n.Substring(0, 4) + '9' + $n.Substring(4)
  }
  return $n
}

function Open-App {
  $chrome = Find-Chrome
  $p = Get-ZapProfile
  Start-Process $chrome -ArgumentList "--profile-directory=`"$p`"", "--app-id=$AppId"
}

function Show-Status {
  "zapdesk $Version"
  $found = Get-InstalledIn
  if ($found.Count -gt 0) { "app instalado no(s) perfil(s): " + ($found -join ', ') } else { 'app NAO instalado (rode: zapdesk setup)' }
  if (Test-Path $ConfFile) { "perfil fixado: " + (Get-Content $ConfFile -Raw).Trim() }
}

function Start-Setup {
  $chrome = Find-Chrome
  $p = Get-SavedProfile
  if ((Get-InstalledIn).Count -gt 0 -and -not $p) { 'O app ja esta instalado. Abrindo...'; Open-App; return }
  if ($p) { Start-Process $chrome -ArgumentList "--profile-directory=`"$p`"", 'https://web.whatsapp.com' }
  else    { Start-Process $chrome -ArgumentList 'https://web.whatsapp.com' }
@'

Abri o WhatsApp Web no Chrome. Agora, nele:

  1. Confira o perfil do Chrome (canto superior direito) e entre com o QR code.
  2. Menu (tres pontos) -> Transmitir, salvar e compartilhar -> Instalar pagina como app.
  3. Na janelinha, troque o nome se quiser (ex.: "WhatsApp") -> Instalar.
  4. Botao direito no icone da barra de tarefas -> Fixar na barra de tarefas.

Dica: em chrome://app-settings deixe "Abrir links compativeis" no app.
Pronto? Rode: zapdesk status
'@ | Write-Output
}

function Open-Draft([string]$phone, [string]$body) {
  $chrome = Find-Chrome
  $p = Get-ZapProfile
  $url = 'https://web.whatsapp.com/send?'
  if ($phone) { $phone = Format-Phone $phone; $url += "phone=$phone&" }
  $url += 'text=' + [Uri]::EscapeDataString($body)
  Start-Process $chrome -ArgumentList "--profile-directory=`"$p`"", "--app=`"$url`""
  $to = ''; if ($phone) { $to = " para +$phone" }
  "rascunho aberto$to. Confira e aperte Enter."
  'Depois feche essa janela e, no app, clique em "Usar nesta janela".'
}

# ---- argumentos ----
$first = ''; if ($args.Count -gt 0) { $first = [string]$args[0] }
switch ($first) {
  ''          { if (-not $MyInvocation.ExpectingInput -and -not [Console]::IsInputRedirected) { Open-App; exit 0 } }
  'setup'     { Start-Setup; exit 0 }
  'status'    { Show-Status; exit 0 }
  'profiles'  { Get-Profiles; exit 0 }
  'use'       {
    if ($args.Count -lt 2) { Die 'use precisa do nome da pasta do perfil (veja: zapdesk profiles)' }
    $p = [string]$args[1]
    if (-not (Test-Path (Join-Path $ChromeDir $p))) { Die "perfil '$p' nao existe (veja: zapdesk profiles)" }
    New-Item -ItemType Directory -Force -Path (Split-Path $ConfFile) | Out-Null
    Set-Content -Path $ConfFile -Value $p -NoNewline -Encoding UTF8
    "perfil fixado: $p"; exit 0
  }
  { $_ -in '-h', '--help', 'help' }          { Show-Usage; exit 0 }
  { $_ -in '-v', '--version', 'version' }    { "zapdesk $Version"; exit 0 }
}

$phone = ''; $words = @(); $fromClip = $false
$i = 0
while ($i -lt $args.Count) {
  $a = [string]$args[$i]
  if ($a -eq '-p' -or $a -eq '--phone') {
    if ($i + 1 -ge $args.Count) { Die '-p precisa do numero' }
    $phone = [string]$args[$i + 1]; $i += 2; continue
  }
  if ($a -eq '-c' -or $a -eq '--clipboard') { $fromClip = $true; $i++; continue }
  if ($a -eq '--') { $words += $args[($i + 1)..($args.Count - 1)]; break }
  if ($a.StartsWith('-')) { Die "opcao desconhecida: $a (veja: zapdesk --help)" }
  $words += $a; $i++
}

$body = ($words -join ' ')
if ($fromClip) { $body = (Get-Clipboard -Raw) }
elseif (-not $body -and $MyInvocation.ExpectingInput) { $body = (@($input) -join "`n") }
elseif (-not $body -and [Console]::IsInputRedirected) { $body = [Console]::In.ReadToEnd() }
if ($body) { $body = $body.TrimEnd("`r", "`n") }

if (-not $body) {
  if ($phone) { Die 'faltou o texto do rascunho' }
  Open-App; exit 0
}
Open-Draft $phone $body
