# Installs the MesloLGL Nerd Font on Windows. Called from WSL by setup.sh.
#   -CheckOnly       exit 0 if the font is installed for all users, otherwise 3
#   -SourceDir DIR   install the font files from DIR
#   -MachineInstall  used by the elevated copy of this script
param(
    [string]$SourceDir = '',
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
$machineDir = Join-Path $env:windir 'Fonts'
$userDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'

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

# Make the fonts usable now instead of after the next sign-in.
function Publish-Fonts([string]$Dir) {
    Add-Type -Namespace TerminalSettings -Name Native -MemberDefinition @'
[DllImport("gdi32.dll", CharSet = CharSet.Unicode)]
public static extern int AddFontResourceW(string path);
[DllImport("user32.dll")]
public static extern bool PostMessage(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);
'@
    foreach ($file in $fonts.Values) {
        $path = Join-Path $Dir $file
        if ([TerminalSettings.Native]::AddFontResourceW($path) -eq 0) { throw "Windows could not load $path" }
    }
    # WM_FONTCHANGE to every top-level window.
    [void][TerminalSettings.Native]::PostMessage([IntPtr]0xffff, 0x1D, [IntPtr]::Zero, [IntPtr]::Zero)
}

if ($CheckOnly) {
    if (Test-FontsInstalled) { exit 0 } else { exit 3 }
}

if ($MachineInstall) {
    Install-Fonts $SourceDir $machineDir 'HKLM:'
    exit 0
}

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
    Write-Output 'Windows will ask for permission to install the font for all users.'
    try {
        $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$script`" -MachineInstall -SourceDir `"$stage`""
        Start-Process powershell.exe -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList $arguments
    } catch {
        Write-Output "Not installed for all users: $($_.Exception.Message)"
    }

    if (Test-FontsInstalled) {
        Publish-Fonts $machineDir
        Write-Output "Installed on Windows for all users: $fontFace"
    } else {
        Install-Fonts $stage $userDir 'HKCU:'
        Publish-Fonts $userDir
        Write-Output "Installed on Windows for your account only: $fontFace"
        Write-Output 'If Windows Terminal cannot find it after a restart, run setup again and allow the prompt.'
    }
} finally {
    Remove-Item -Recurse -Force -LiteralPath $stage
}
