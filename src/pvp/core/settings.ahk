; ============================================================
; pvp/core/settings.ahk
; The first things: loads the settings and gives every macro its key.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

SetBatchLines, -1
SetMouseDelay, -1
SetWorkingDir, %A_ScriptDir%
global Version := AppVersion("pvp"), Paused := false, NoteBusy := false, TopRow := 0, Page := "", Pages := {Home: [], Macros: [], Settings: []}
global Assets := A_ScriptDir "\assets\", Logos := Assets "logos\pvp\", Icons := Assets "icons\"
global RunList := "HKCU\Software\Microsoft\Windows\CurrentVersion\Run"

If (!FileExist(Logos "logo_home.png") or !FileExist(Icons "tabs\macros.png")) {
    MsgBox, 262160, Kiyoko's PvP, The "assets" folder is missing.`nExtract everything from the download again.
    ExitApp
}

; settings are in the folder of the user, so an update never touches them
EnvGet, Base, LOCALAPPDATA
global Ini := Base "\KiyokoMacro\pvp.ini"
FileCreateDir, %Base%\KiyokoMacro

For i, m in Macros {
    IniRead, got, %Ini%, % m.id, On, 0
    m.on := got = 1
    IniRead, got, %Ini%, % m.id, Key, % ""
    If (RegExMatch(got, "^F[1-8]$") or (got = "None" and Macros.Length() > 8))
        m.key := got, m.own := true
}

; a new macro from an update never takes a key that the user has chosen for another one
For i, m in Macros
    If (!m.own and KeyWrong(m.key, i) != "")
        For _, k in ["F2", "F3", "F4", "F5", "F6", "F1", "F7", "F8", "None"]
            If (KeyWrong(k, i) = "") {
                m.key := k
                Break
            }

KeysSet()

IniRead, InTray, %Ini%, Settings, StartInTray, 0
IniRead, ToTray, %Ini%, Settings, CloseToTray, 1
RegRead, WithWindows, %RunList%, Kiyoko's PvP
