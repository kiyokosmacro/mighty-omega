; ============================================================
; cook/core/start.ahk
; The first things: the version, the folder for the settings, and the checks before the window opens.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

SetBatchLines, -1
SetWorkingDir, %A_ScriptDir%
OnExit("LetGo") ; the first one, so nothing stays pressed
global Version := AppVersion("cook"), Page := "", Pages := {Home: [], Cook: [], Ingredients: [], Can: [], Settings: []}
global StartMouse := "the pan", Aptitude := 0, KWait := true, Cooking := "" ; KWait: K was not pressed yet, Cooking: the name of the food

; the log stands above the one from Kiyoko's Macro when both are open
global LogName := "AutoCook", LogTitle := "Kiyoko's AutoCook Log", LogAbove := "Kiyoko's Status Window"
KeyK(false) ; only while it cooks

; settings are in the folder of the user, so an update never touches them
EnvGet, Base, LOCALAPPDATA
global Ini := Base "\KiyokoMacro\cook.ini"
FileCreateDir, %Base%\KiyokoMacro
IniRead, Aptitude, %Ini%, Settings, Aptitude, 0

If (UI_Changed()) {
    MsgBox, 262160, Kiyoko's AutoCook, You changed the scale of Windows.`nSign out of Windows and in again, then open AutoCook.
    ExitApp
}

If (!FileExist("assets\icons\recipes") or !FileExist("assets\logos\cook")) {
    MsgBox, 262160, Kiyoko's AutoCook, The "assets" folder is missing or too old.`nExtract everything from the download again.
    ExitApp
}
