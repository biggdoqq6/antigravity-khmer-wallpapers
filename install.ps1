<#
.SYNOPSIS
  1-Line Windows Installer for Antigravity Khmer Wallpapers - Angkor Edition by Heang (v1.3.1).

.EXAMPLE
  irm https://raw.githubusercontent.com/biggdoqq6/antigravity-khmer-wallpapers/main/install.ps1 | iex

.EXAMPLE
  $env:ANGKOR_ACTION = "uninstall"; irm https://raw.githubusercontent.com/biggdoqq6/antigravity-khmer-wallpapers/main/install.ps1 | iex
#>
param(
  [ValidateSet('install', 'uninstall', 'restore', 'status', 'verify', 'repair', 'auto-patch')]
  [string]$Action = $(
    if ($env:ANGKOR_ACTION) { $env:ANGKOR_ACTION }
    elseif ($env:ASCII_WALLPAPERS_ACTION) { $env:ASCII_WALLPAPERS_ACTION }
    else { 'install' }
  ),

  [string]$Path = $(if ($env:ANTIGRAVITY_APP_PATH) { $env:ANTIGRAVITY_APP_PATH } else { '' }),

  [string]$Ref = $(if ($env:ANGKOR_REF) { $env:ANGKOR_REF } else { 'main' })
)

$ErrorActionPreference = 'Stop'

foreach ($envName in @('ANGKOR_ACTION', 'ASCII_WALLPAPERS_ACTION')) {
  if (Test-Path "Env:$envName") { Remove-Item "Env:$envName" -ErrorAction SilentlyContinue }
}

$RepoOwner = 'biggdoqq6'
$RepoName  = 'antigravity-khmer-wallpapers'
$BaseUrl   = "https://raw.githubusercontent.com/$RepoOwner/$RepoName/$Ref"
$Bundle    = @(
  'angkor-cli.cjs',
  'angkor-main.js',
  'angkor-cute-pack.js',
  'angkor-engine.js',
  'angkor-ui.js',
  'version.json'
)

function Find-NodeBinary {
  $cmd = Get-Command node -ErrorAction SilentlyContinue
  if ($cmd -and $cmd.Source) { return $cmd.Source }
  $paths = @(
    (Join-Path $env:ProgramFiles 'nodejs\node.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'nodejs\node.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\nodejs\node.exe'),
    (Join-Path $env:USERPROFILE 'scoop\shims\node.exe')
  )
  if ($env:NVM_SYMLINK) { $paths += (Join-Path $env:NVM_SYMLINK 'node.exe') }
  foreach ($p in $paths) {
    if ($p -and (Test-Path -LiteralPath $p)) { return $p }
  }
  return $null
}

function Start-AngkorInstaller {
  Write-Host ""
  Write-Host "Antigravity Khmer Wallpapers - Angkor Edition by Heang (v1.3.1)" -ForegroundColor Yellow
  Write-Host ""

  $nodeExe = Find-NodeBinary
  if (-not $nodeExe) {
    Write-Host "Error: Node.js 18+ is required, but 'node' was not found." -ForegroundColor Red
    Write-Host "Install via winget: winget install OpenJS.NodeJS.LTS" -ForegroundColor Yellow
    Write-Host "Or download from:   https://nodejs.org" -ForegroundColor Yellow
    return 1
  }

  $major = [int](& $nodeExe -p "process.versions.node.split('.')[0]")
  if ($major -lt 18) {
    Write-Host "Error: Node.js 18+ is required (found $(& $nodeExe -v))." -ForegroundColor Red
    return 1
  }

  if ($Action -in @('install', 'uninstall', 'restore')) {
    if (Get-Process -Name 'Antigravity' -ErrorAction SilentlyContinue) {
      Write-Host "Error: Close Antigravity completely (including system tray) before running '$Action'." -ForegroundColor Red
      return 1
    }
  }

  $workDir = $null
  $tempDir = $null

  if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'angkor-cli.cjs')) -and (Test-Path (Join-Path $PSScriptRoot 'angkor-engine.js'))) {
    $workDir = $PSScriptRoot
  } else {
    $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("angkor-wallpapers-" + [System.Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    $workDir = $tempDir

    Write-Host "==> Downloading Angkor Edition ($Ref) from github.com/$RepoOwner/$RepoName ..." -ForegroundColor Cyan
    foreach ($file in $Bundle) {
      Invoke-WebRequest -Uri "$BaseUrl/$file" -OutFile (Join-Path $workDir $file) -UseBasicParsing
    }
  }

  try {
    Write-Host "==> Running '$Action'..." -ForegroundColor Cyan
    $cliArgs = @((Join-Path $workDir 'angkor-cli.cjs'), $Action)
    if ($Path) { $cliArgs += $Path }

    & $nodeExe @cliArgs | Out-Host
    $code = $LASTEXITCODE
    if ($code -ne 0) { return $code }

    Write-Host ""
    if ($Action -eq 'install') {
      Write-Host "Done! Reopen Antigravity and click Themes (or press Ctrl+Alt+W) - Angkor Edition by Heang." -ForegroundColor Green
    } elseif ($Action -in @('uninstall', 'restore')) {
      Write-Host "Done! Original Antigravity restored." -ForegroundColor Green
    }
    return 0
  } finally {
    if ($tempDir -and (Test-Path -LiteralPath $tempDir)) {
      Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
}

$rc = Start-AngkorInstaller
if ($PSCommandPath) { exit $rc }
$global:LASTEXITCODE = $rc
