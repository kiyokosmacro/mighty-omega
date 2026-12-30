; ============================================================
; shared/update/start.ahk
; Automatic updates for both apps, one setup updates both.
; The app itself needs UP_Look(text), it changes the button, and the labels UpdateButton and UpdateLater.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Start
; ------------------------------------------------------------

UP_Start(app, version) {
    global UP
    EnvGet, base, LOCALAPPDATA

    ; only for testing: a file next to the exe names a folder that is used instead of GitHub
    from := ""
    If (A_IsCompiled)
        IniRead, from, %A_ScriptDir%\update_test.ini, Test, From, %A_Space%
    base .= from = "" ? "\KiyokoMacro" : "\KiyokoMacroTest"
    UP := {app: app, version: version, from: from, state: "idle", dir: base "\Update", ini: base "\updates.ini", manual: false, installing: false, quiet: false, req: "", names: ""}
    UP.setup := UP.dir "\Kiyokos-Macro-Setup.exe"
    FileCreateDir, % UP.dir
    IniRead, auto, % UP.ini, Updates, Auto, 1
    UP.auto := auto != 0
    UP.closeMsg := DllCall("RegisterWindowMessage", "Str", "KiyokoUpdateClose" (from = "" ? "" : "Test"), "UInt")
    OnMessage(UP.closeMsg, "UP_CloseNow")
    OnExit("UP_OnExit")
    SetTimer, UP_Auto, -3000
}

; A while after the start, then every 6 hours. Never during a training
UP_Auto() {
    global UP, AutoMode
    SetTimer, UP_Auto, -21600000
    If (UP.state = "ready" or UP.req != "")
        Return
    UP.tell := UP_Training() ; then it only says it in Discord and downloads nothing. PvP has no Discord
    If (!UP.auto) { ; Auto is always the newest one at the next start, so that is still said while it runs
        If (UP.tell and AutoMode and UP_UsesAuto())
            UP.manual := false, UP.list := "", UP_Get("auto-version", "UP_GotAuto")
    } Else If (!UP.tell or IsFunc("WH_NewVersion"))
        UP_Check(false)
}

UP_SetAuto(on) {
    global UP
    UP.auto := on ? true : false
    IniWrite, % on ? 1 : 0, % UP.ini, Updates, Auto
    If (on)
        SetTimer, UP_Auto, -300
    Else If (UP.state = "ready") { ; the waiting update is gone, like in Blip
        FileDelete, % UP.setup
        UP_Bar(""), UP_State("idle")
    }
}

; ------------------------------------------------------------
; The button
; ------------------------------------------------------------

; The button
UP_Click() {
    global UP
    If (UP.state = "ready")
        UP_Install()
    Else If (UP.state = "page")
        Run, https://github.com/kiyokosmacro/mighty-omega/releases/latest
    Else If (UP.req = "")
        UP_Check(true)
}

UP_State(state) {
    global UP
    texts := {idle: "Check for updates", checking: "Checking...", latest: "You're up to date", updating: "Updating...", ready: "Restart to update", error: "Couldn't check for updates", page: "Open the download page", training: "Not while it trains"}
    If (state != "training")
        UP.state := state
    If (UP.manual or state = "idle" or state = "ready" or state = "page") ; the automatic check does not change the button until there is something
        UP_Look(texts[state])
    If (state = "latest" or state = "error" or state = "training")
        SetTimer, UP_Calm, -3000
}

UP_Calm() {
    global UP
    If (UP.state = "latest" or UP.state = "error")
        UP_State("idle")
    Else If (UP.state = "ready")
        UP_State("ready")
}

UP_Training() {
    h := DllCall("OpenMutex", "UInt", 0x100000, "Int", 0, "Str", "KiyokoTraining", "Ptr"), there := h != 0 or A_LastError = 5
    If (h)
        DllCall("CloseHandle", "Ptr", h)
    Return there
}
