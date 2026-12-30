# ============================================================
# installer/build.ps1
# Builds the apps and the setup into dist.
#
# Copyright (c) 2026 fr0st (https://fr0st.xyz)
# PolyForm Noncommercial 1.0.0, see LICENSE.
# Contributions are welcome. Do not sell this code.
# ============================================================

param(
    [string]$Out,
    [switch]$Test, # own names and folder, never touches the real installation
    [string]$MacroVersion, # these three only work with -Test
    [string]$PvpVersion,
    [string]$CookVersion,
    [string]$AutoHotkey = "$env:ProgramFiles\AutoHotkey",
    [string]$Nsis
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
if (!$Out) { $Out = Join-Path $root 'dist' }
$utf = New-Object Text.UTF8Encoding $false

# On GitHub the key comes from a secret. The programs started here must not see it
$keyText = $env:KIYOKO_UPDATE_KEY
$env:KIYOKO_UPDATE_KEY = $null

# ------------------------------------------------------------
# Tools and versions
# ------------------------------------------------------------

$compiler = "$AutoHotkey\Compiler"
if (!$Nsis) { $Nsis = @("$env:LOCALAPPDATA\tauri\NSIS\makensis.exe", "${env:ProgramFiles(x86)}\NSIS\makensis.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1 }

if (!(Test-Path "$compiler\Ahk2Exe.exe")) { throw 'AutoHotkey v1.1 with its compiler is missing.' }
if (!$nsis) { throw 'NSIS is missing.' }

$versions = [IO.File]::ReadAllText("$root\VERSION.json") | ConvertFrom-Json
if ($Test -and $MacroVersion) { $versions.macro = $MacroVersion }
if ($Test -and $PvpVersion) { $versions.pvp = $PvpVersion }
if ($Test -and $CookVersion) { $versions.cook = $CookVersion }

$macroVersion = $versions.macro
$pvpVersion = $versions.pvp
$cookVersion = $versions.cook
if (@($macroVersion, $pvpVersion, $cookVersion) -notmatch '^\d+\.\d+\.\d+$') { throw 'VERSION.json needs three versions with three numbers, like 5.0.0.' }

# The Auto code is paid and must never be in the setup
$paid = Get-ChildItem "$root\src" -Recurse -Filter *.ahk | Where-Object { [IO.File]::ReadAllText($_.FullName) -match '(?m)^(AutoStart:|AutoTrain:|AU_Sleep\(|HUD_StartGameMacro\(|SV_Switch\()' }
if ($paid) { throw "Paid Auto code is in $($paid[0].FullName). It belongs in the macro folder of the website." }

if (!$Test -and [IO.File]::ReadAllText("$root\src\macro\license\server.ahk") -notmatch 'global LIC_PUB := "[0-9A-F]{144}"') { throw 'src\macro\license\server.ahk needs the public key of the server (LIC_PUB). The server prints it when it starts.' }

# ------------------------------------------------------------
# A clean copy with the versions in it
# ------------------------------------------------------------

# Only what the setup needs, so nothing private gets in
$work = Join-Path $env:TEMP "kiyoko_build_$(Get-Date -Format yyyyMMdd_HHmmss)"
New-Item -ItemType Directory "$work\installer", "$work\assets\logos", $Out -Force | Out-Null

# Without the dev folder
New-Item -ItemType Directory "$work\src\macro" | Out-Null
Get-ChildItem "$root\src" -Directory | Where-Object Name -ne 'macro' | Copy-Item -Destination "$work\src" -Recurse
Get-ChildItem "$root\src\macro" -Directory | Where-Object Name -ne 'dev' | Copy-Item -Destination "$work\src\macro" -Recurse

Copy-Item "$root\assets\icons" "$work\assets" -Recurse
Copy-Item "$root\assets\logos\macro", "$root\assets\logos\pvp", "$root\assets\logos\cook" "$work\assets\logos" -Recurse
Copy-Item "$root\LICENSE" $work
Copy-Item "$PSScriptRoot\installer.nsi", "$PSScriptRoot\side.bmp" "$work\installer"

# The versions go into the code
function Replace-Text($file, $from, $to) {
    $text = [IO.File]::ReadAllText("$work\src\$file")
    if (!$text.Contains($from)) { throw "$from is missing in src\$file." }
    [IO.File]::WriteAllText("$work\src\$file", $text.Replace($from, $to), $utf)
}
Replace-Text 'macro\core\start.ahk' 'AppVersion("macro")' "`"$macroVersion`""
Replace-Text 'pvp\core\settings.ahk' 'AppVersion("pvp")' "`"$pvpVersion`""
Replace-Text 'cook\core\start.ahk' 'AppVersion("cook")' "`"$cookVersion`""

# A test has its own settings
if ($Test) {
    foreach ($f in 'macro\core\start.ahk', 'macro\webhook\sending\pictures.ahk', 'pvp\core\settings.ahk', 'cook\core\start.ahk') {
        $text = [IO.File]::ReadAllText("$work\src\$f")
        [IO.File]::WriteAllText("$work\src\$f", ($text -replace '\\KiyokoMacro(?=[\\\r\n])', '\KiyokoMacroTest'), $utf)
    }
}

# ------------------------------------------------------------
# The apps
# ------------------------------------------------------------

function Compile($name, $version, $icon, $base) {
    $info = ";@Ahk2Exe-SetName $name`r`n;@Ahk2Exe-SetDescription $name`r`n;@Ahk2Exe-SetVersion $version`r`n;@Ahk2Exe-SetCopyright fr0st`r`n;@Ahk2Exe-SetCompanyName fr0st`r`n"

    # The compiler needs the BOM to read it as UTF-8
    [IO.File]::WriteAllText("$work\$name.ahk", $info + [IO.File]::ReadAllText("$root\$name.ahk"), (New-Object Text.UTF8Encoding $true))

    # Not packed, antivirus programs flag packed files more often
    $list = '/in', "`"$work\$name.ahk`"", '/out', "`"$work\$name.exe`"", '/icon', "`"$work\$icon`"", '/bin', "`"$base`"", '/compress', '0', '/silent'
    $p = Start-Process "$compiler\Ahk2Exe.exe" -ArgumentList $list -PassThru
    if (!$p.WaitForExit(60000)) {
        Stop-Process -Id $p.Id -Force
        throw "Compiling $name takes too long."
    }
    if (!(Test-Path "$work\$name.exe")) { throw "Could not compile $name." }

    # No dev testing and no paid code in the finished exe
    $inside = [Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes("$work\$name.exe"))
    foreach ($bad in 'Dev testing', 'BuildDev:', 'BuildDevAuto:', 'DEV_ReadFolder(', 'AutoStart:', 'AU_Sleep(', 'HUD_StartGameMacro(row') {
        if ($inside.Contains($bad)) { throw "$bad is in $name.exe, that must not get out." }
    }
}

# The macro needs AutoHotkeyU64.exe, or it can not start Auto
Compile "Kiyoko's Mighty Omega Macro" $macroVersion 'assets\logos\macro\logo_tray.ico' "$AutoHotkey\AutoHotkeyU64.exe"
Compile "Kiyoko's PvP" $pvpVersion 'assets\logos\pvp\logo_tray.ico' "$compiler\Unicode 64-bit.bin"
Compile "Kiyoko's AutoCook" $cookVersion 'assets\logos\cook\logo_tray.ico' "$compiler\Unicode 64-bit.bin"

# ------------------------------------------------------------
# The setup and its signature
# ------------------------------------------------------------

# src\shared\update looks for this name
$setup = Join-Path $Out "Kiyokos-Mighty-Omega_${macroVersion}_x64-setup.exe"

$list = '/V2', "/DSRC=$work", "/DOUT=$setup", "/DMACRO_VERSION=$macroVersion", "/DPVP_VERSION=$pvpVersion", "/DCOOK_VERSION=$cookVersion"
if ($Test) { $list += '/DTEST' }
& $nsis $list "$work\installer\installer.nsi"
if ($LASTEXITCODE) { throw 'NSIS could not make the installer.' }

# The updater only installs a setup that is signed with this key
$keyFile = "$env:USERPROFILE\.kiyoko\update_key.txt"
if (!$keyText) {
    if (!(Test-Path $keyFile)) { throw "The secret key is missing: $keyFile. Take it from the backup, a new one would not work for the installed apps." }
    $keyText = [IO.File]::ReadAllText($keyFile)
}

$key = [Security.Cryptography.CngKey]::Import([Convert]::FromBase64String($keyText.Trim()), [Security.Cryptography.CngKeyBlobFormat]::EccPrivateBlob)
$public = ($key.Export([Security.Cryptography.CngKeyBlobFormat]::EccPublicBlob) | ForEach-Object { $_.ToString('X2') }) -join ''
if (!(Get-ChildItem "$root\src\shared\update" -Filter *.ahk | Where-Object { [IO.File]::ReadAllText($_.FullName).Contains($public) })) { throw 'This key does not belong to the one in src\shared\update.' }

$hash = [Security.Cryptography.SHA256]::Create().ComputeHash([IO.File]::ReadAllBytes($setup))
$sig = (New-Object Security.Cryptography.ECDsaCng $key).SignHash($hash)
[IO.File]::WriteAllText("$setup.sig", (($sig | ForEach-Object { $_.ToString('X2') }) -join ''), $utf)

# A test gets its own VERSION.json next to the setup
if ($Test) { [IO.File]::WriteAllText((Join-Path $Out 'VERSION.json'), "{`n  `"macro`": `"$macroVersion`",`n  `"pvp`": `"$pvpVersion`",`n  `"cook`": `"$cookVersion`"`n}`n", $utf) }

"Macro $macroVersion, PvP $pvpVersion, AutoCook ${cookVersion}: $setup, $([Math]::Round((Get-Item $setup).Length / 1MB, 2)) MB"
