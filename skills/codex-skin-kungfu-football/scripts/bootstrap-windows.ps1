[CmdletBinding()]
param(
  [switch]$NoApply,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$ArchiveUrl = 'https://github.com/mcgfdata/codex-skin-kungfu-football/archive/refs/heads/main.zip'
$PublicName = '功夫女足'

if ($DryRun) {
  Write-Host "Would download the $PublicName setup repository: $ArchiveUrl"
  Write-Host 'Would then run Setup.ps1, including automatic dependency setup.'
  exit 0
}

$temporary = Join-Path ([System.IO.Path]::GetTempPath()) ('kungfufootball-skill-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $temporary | Out-Null
try {
  [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
  $archivePath = Join-Path $temporary 'skin.zip'
  Invoke-WebRequest -Uri $ArchiveUrl -OutFile $archivePath -UseBasicParsing
  $extractRoot = Join-Path $temporary 'extract'
  Expand-Archive -LiteralPath $archivePath -DestinationPath $extractRoot -Force
  $setup = Join-Path $extractRoot 'codex-skin-kungfu-football-main\Setup.ps1'
  if (-not (Test-Path -LiteralPath $setup -PathType Leaf)) { throw "$PublicName Setup.ps1 is missing." }
  if ($NoApply) { & $setup -NoApply } else { & $setup }
} finally {
  Remove-Item -LiteralPath $temporary -Recurse -Force -ErrorAction SilentlyContinue
}
