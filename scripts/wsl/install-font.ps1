# Installs the MesloLGL Nerd Font for the current Windows user. Run by setup.sh.
# With no -Source, only reports whether the font is installed (exit 0) or not (exit 1).
param([string]$Source)
$ErrorActionPreference = 'Stop'

$styles = 'Regular', 'Bold', 'Italic', 'BoldItalic'
$subKey = 'Software\Microsoft\Windows NT\CurrentVersion\Fonts'

if (-not $Source) {
    $registered = foreach ($hive in 'HKCU:', 'HKLM:') {
        $key = Get-Item "$hive\$subKey" -ErrorAction SilentlyContinue
        if ($key) { $key.GetValueNames() | ForEach-Object { Split-Path $key.GetValue($_) -Leaf } }
    }
    foreach ($style in $styles) {
        if ($registered -notcontains "MesloLGLNerdFont-$style.ttf") { exit 1 }
    }
    exit 0
}

$fontDir = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
New-Item -ItemType Directory -Force $fontDir | Out-Null
if (-not (Test-Path "HKCU:\$subKey")) { New-Item "HKCU:\$subKey" -Force | Out-Null }

Add-Type -Namespace TerminalSettings -Name Native -MemberDefinition @'
[DllImport("gdi32.dll", CharSet = CharSet.Unicode)]
public static extern int AddFontResourceW(string path);
[DllImport("user32.dll")]
public static extern bool PostMessage(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);
'@

foreach ($style in $styles) {
    $file = "MesloLGLNerdFont-$style.ttf"
    $target = "$fontDir\$file"
    if (-not (Test-Path $target)) { Copy-Item "$Source\$file" $target }
    New-ItemProperty "HKCU:\$subKey" -Name "MesloLGL Nerd Font $style (TrueType)" -Value $target -PropertyType String -Force | Out-Null
    if ([TerminalSettings.Native]::AddFontResourceW($target) -eq 0) { throw "Windows could not load $target" }
}
# Tell running programs that the font list changed (WM_FONTCHANGE).
[void][TerminalSettings.Native]::PostMessage([IntPtr]0xffff, 0x1D, [IntPtr]::Zero, [IntPtr]::Zero)
