; ============================================================
; macro/core/start.ahk
; The first things: the version, the folder for the settings, and the checks before the window opens.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

SetCapsLockState, Off 
SetBatchLines -1
ListLines, Off ; nobody can look at the last lines of code in the window of AutoHotkey

; The Auto tab runs as a second script: this one plus the paid code from the server (src\macro\license\auto.ahk). Then the pictures are not next to it
EnvGet, HomeDir, KIYOKO_HOME
global AutoMode := HomeDir != "" and IsLabel("AutoStart")
SetWorkingDir, % AutoMode ? HomeDir : A_ScriptDir
OnExit("LetGo") ; the first one, so no key stays down while the others still send something
global LogName := "Kiyoko's Macro", LogTitle := "Kiyoko's Status Window", LogAbove := ""
global KWait := true ; no training was started with K yet, so there is nothing to pause
KeyK(false) ; the trainings turn it on
Version := AppVersion("macro") ; from VERSION.json, build.ps1 writes the number into the exe

; the settings are in the folder of the user, so an update or a new install never touches them. The ones of 4.1 next to the macro are taken over once
EnvGet, SetBase, LOCALAPPDATA
global SetFile := SetBase "\KiyokoMacro\settings.ini"
FileCreateDir, %SetBase%\KiyokoMacro
global LogDir := SetBase "\KiyokoMacro\Logs" ; only used with DevMode, see src\macro\dev

If (AutoMode)
    LIC_NameAuto()
Else
    LIC_CloseAuto() ; like #SingleInstance, for the one that runs Auto

; the PC restarted while Auto was running, see src\macro\window\restart.ahk. BackAfter = for how many seconds it was gone, "" = a normal start
global RestartOver := false, BackAfter := ""
If (AutoMode) {
    EnvGet, BackAfter, KIYOKO_BACK
    EnvSet, KIYOKO_BACK
    OnExit("RS_Exit")
} Else If (A_Args[1] = "/goon") { ; opened by Windows
    BackAfter := RS_On() ? RS_Since() : ""
    If (BackAfter = "")
        ExitApp
    OnExit("RS_Exit")
} Else {
    RS_Clear()
    If (RS_On())
        RS_Startup(true) ; it can be in another folder now
}

If (!FileExist(SetFile) and FileExist("settings.ini")) {
    FileCopy, settings.ini, %SetFile%
    IniDelete, %SetFile%, Data ; the boxes were different then, only the webhook and the user ID are taken over
}

If (UI_Changed()) {
    MsgBox, 262160, Kiyoko's Mighty Omega Macro, You changed the scale of Windows.`nSign out of Windows and in again, then open the macro.
    ExitApp
}

If (!FileExist("assets\icons\tabs") or !FileExist("assets\logos\macro")) { ; also true when only the .ahk was updated
    MsgBox, The "assets" folder is missing or too old.`nExtract everything from the download again.
    ExitApp
}
