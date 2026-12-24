# Installs the Meslo Nerd Font on Windows and selects it in Windows Terminal.
# Called from WSL by scripts/linux/setup.sh. Must run in Windows PowerShell 5.1.
param(
  [string]$SourceDir = '',
  [string]$ProfileId = '',
  [switch]$CheckOnly,
  [switch]$MachineInstall
)

$ErrorActionPreference = 'Stop'

$fontFace = 'MesloLGL Nerd Font'
$fonts = @{
  "$fontFace Regular (TrueType)"     = 'MesloLGLNerdFont-Regular.ttf'
  "$fontFace Bold (TrueType)"        = 'MesloLGLNerdFont-Bold.ttf'
  "$fontFace Italic (TrueType)"      = 'MesloLGLNerdFont-Italic.ttf'
  "$fontFace Bold Italic (TrueType)" = 'MesloLGLNerdFont-BoldItalic.ttf'
}
$fontsKey = 'Software\Microsoft\Windows NT\CurrentVersion\Fonts'

# A per-user install does not count, so running setup again retries for all users.
function Test-FontsInstalled {
  $key = Get-ItemProperty -Path "HKLM:\$fontsKey" -ErrorAction SilentlyContinue
  if (-not $key) { return $false }
  $missing = @($fonts.Keys | Where-Object { -not $key.PSObject.Properties[$_] })
  return $missing.Count -eq 0
}

function Install-Fonts([string]$From, [string]$To, [string]$Root) {
  New-Item -ItemType Directory -Force -Path $To | Out-Null
  if (-not (Test-Path "$Root\$fontsKey")) {
    New-Item -Force -Path "$Root\$fontsKey" | Out-Null
  }
  foreach ($name in $fonts.Keys) {
    $file = $fonts[$name]
    $target = Join-Path $To $file
    if (-not (Test-Path $target)) {
      Copy-Item -Path (Join-Path $From $file) -Destination $target
    }
    # Machine fonts are registered by file name, per-user fonts by full path.
    $value = $target
    if ($Root -eq 'HKLM:') { $value = $file }
    New-ItemProperty -Force -Path "$Root\$fontsKey" -Name $name -Value $value -PropertyType String | Out-Null
  }
}

function Set-TerminalFont([string]$Id) {
  # A fragment changes the profile without editing the user's settings.json.
  $dir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\terminal-settings'
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $fragment = @{ profiles = @(@{ updates = $Id; font = @{ face = $fontFace } }) }
  $json = ConvertTo-Json -InputObject $fragment -Depth 5
  [IO.File]::WriteAllText((Join-Path $dir 'meslo.json'), $json)
}

if ($CheckOnly) {
  if (Test-FontsInstalled) { exit 0 } else { exit 3 }
}

if ($MachineInstall) {
  Install-Fonts $SourceDir (Join-Path $env:windir 'Fonts') 'HKLM:'
  exit 0
}

if (Test-FontsInstalled) {
  Write-Output "Already installed on Windows: $fontFace"
} else {
  # An elevated process may not be able to read \\wsl.localhost, so stage in TEMP.
  $stage = Join-Path $env:TEMP ('terminal-settings-font-' + [guid]::NewGuid())
  New-Item -ItemType Directory -Path $stage | Out-Null
  try {
    foreach ($file in $fonts.Values) {
      Copy-Item -Path (Join-Path $SourceDir $file) -Destination $stage
    }
    $script = Join-Path $stage 'install.ps1'
    Copy-Item -Path $PSCommandPath -Destination $script

    # Windows Terminal can lose per-user fonts after a restart, so prefer all users.
    $installed = $false
    Write-Output 'Windows will ask for permission to install the font for all users.'
    try {
      $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$script`" -MachineInstall -SourceDir `"$stage`""
      $process = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -WindowStyle Hidden -ArgumentList $arguments
      $installed = $process.ExitCode -eq 0
    } catch {
      $installed = $false
    }

    if ($installed) {
      Write-Output "Installed on Windows for all users: $fontFace"
    } else {
      Install-Fonts $stage (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts') 'HKCU:'
      Write-Output "Installed on Windows for your account only: $fontFace"
      Write-Output 'If Windows Terminal cannot find it after a restart, run setup again and allow the prompt,'
      Write-Output 'or right-click the font files and choose "Install for all users".'
    }
  } finally {
    Remove-Item -Recurse -Force -LiteralPath $stage
  }
}

if ($ProfileId -match '^\{[0-9a-fA-F-]{36}\}$') {
  Set-TerminalFont $ProfileId
  Write-Output "Selected $fontFace for this Windows Terminal profile."
} else {
  Write-Output 'Not running in Windows Terminal, so its profile font was not changed.'
}
