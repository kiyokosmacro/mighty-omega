; ============================================================
; macro/window/restart.ahk
; Go on after a restart: starts Auto again when the PC went off while it was running.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Remembering that Auto runs
; ------------------------------------------------------------

; In the registry and not in a file: Windows repairs that one after a power cut, a file can be empty then
RS_Key() {
    Return "HKCU\Software\KiyokoMacro\" (InStr(SetFile, "KiyokoMacroTest") ? "RestartTest" : "Restart")
}

RS_On() {
    IniRead, on, %SetFile%, Auto, AfterRestart, 0
    Return on = 1
}

; LogHover calls it 10 times a second, also in a pause. Only Auto that really runs is remembered, paused with K is not
RS_Mark() {
    global WH_S
    static on := "", was := true, next := 0

    If (on = "")
        on := AutoMode and RS_On()
    If (!on or !IsObject(WH_S) or !WH_S.hello)
        Return

    If (A_IsPaused or WH_S.ended) {
        If (was)
            RS_Clear()
        was := false
        Return
    }

    If (was and A_TickCount < next)
        Return
    was := true, next := A_TickCount + 30000
    RegWrite, REG_SZ, % RS_Key(), Alive, %A_NowUTC%
    RS_Flush()
}

RS_Clear() {
    RegDelete, % RS_Key(), Alive
    RS_Flush()
}

; Windows keeps changes in the memory for a while. Without this the last ones are gone when the power is
RS_Flush() {
    If (DllCall("advapi32\RegOpenKeyEx", "Ptr", -2147483647, "Str", "Software\KiyokoMacro", "UInt", 0, "UInt", 0x20019, "Ptr*", key)) ; HKCU, to read
        Return false
    done := DllCall("advapi32\RegFlushKey", "Ptr", key) = 0
    DllCall("advapi32\RegCloseKey", "Ptr", key)
    Return done
}

; Closed by the user = nothing to go on with. When Windows closes it, the PC restarts
RS_Exit(reason := "") {
    If (!RestartOver and reason != "Logoff" and reason != "Shutdown")
        RS_Clear()
}

; How many seconds ago Auto was still running, "" = it was not
RS_Since() {
    RegRead, alive, % RS_Key(), Alive
    If (ErrorLevel or !RegExMatch(alive, "^\d{14}$"))
        Return ""
    off := A_NowUTC
    EnvSub, off, %alive%, Seconds
    Return Max(0, off)
}

; A PC that crashes again and again: counts this restart and gives how many there were in the last hour
RS_Count() {
    RegRead, list, % RS_Key(), Times
    keep := A_NowUTC, n := 1

    Loop, Parse, list, `,
    {
        If (!RegExMatch(A_LoopField, "^\d{14}$"))
            Continue
        age := A_NowUTC
        EnvSub, age, %A_LoopField%, Seconds
        If (age >= 0 and age < 3600)
            keep .= "," A_LoopField, n++
    }

    RegWrite, REG_SZ, % RS_Key(), Times, %keep%
    RS_Flush()
    Return n
}

; ------------------------------------------------------------
; Opening with Windows
; ------------------------------------------------------------

; The macro is opened at every start of Windows, and closes again at once when there is nothing to go on with
RS_Startup(on) {
    list := "HKCU\Software\Microsoft\Windows\CurrentVersion\Run", name := "Kiyoko's Mighty Omega Macro" (InStr(SetFile, "KiyokoMacroTest") ? " (test)" : "")
    If (on)
        RegWrite, REG_SZ, %list%, %name%, % (A_IsCompiled ? "" : """" A_AhkPath """ ") """" A_ScriptFullPath """ /goon"
    Else
        RegDelete, %list%, %name%
}

RestartText:
    GuiControlGet, RestartPick,, au33
    GuiControl,, au33, % !RestartPick

RestartPick:
    GuiControlGet, RestartPick,, au33
    IniWrite, %RestartPick%, %SetFile%, Auto, AfterRestart
    RS_Startup(RestartPick)
    If (RestartPick) {
        Gui, 1:+OwnDialogs
        MsgBox, 262208, Kiyoko's Mighty Omega Macro, Your PC has to start by itself too:`n`n1. Turn on "Restore on AC power loss" in your BIOS. The name can be different, most laptops do not have it.`n`n2. Windows has to sign in without your password or PIN. Anyone near your PC can use it then.
    }
Return

; ------------------------------------------------------------
; The PC is back
; ------------------------------------------------------------

; Comes here instead of showing the window
RestartAsk:
    RestartTimes := RS_Count()
    If (RestartTimes > 3) {
        RS_GiveUp("Your PC keeps restarting", "It restarted " RestartTimes " times in an hour, so Auto does not go on.")
        Return
    }

    RestartLeft := 30
    Gui, Back:New, +AlwaysOnTop -DPIScale -MinimizeBox +HwndBackHwnd, Kiyoko's Mighty Omega Macro
    Gui, Back:Add, Text, x20 y18 w260 h16 Center, Your PC restarted while Auto was running.
    Gui, Back:Add, Text, x20 y38 w260 h16 Center vRestartSays, Auto goes on in 30 seconds.
    Gui, Back:Add, Button, x45 y68 w100 h23 gRestartGo, Start now
    Gui, Back:Add, Button, x155 y68 w100 h23 gBackGuiClose, Cancel
    UI_Fit(BackHwnd)
    Gui, Back:Show, w300 h108 NoActivate
    Gui, 1:Default
    SetTimer, RestartTick, 1000
Return

RestartTick:
    RestartLeft--
    If (RestartLeft > 0) {
        GuiControl, Back:, RestartSays, % "Auto goes on in " RestartLeft (RestartLeft = 1 ? " second." : " seconds.")
        Return
    }
Goto, RestartGo

BackGuiEscape:
BackGuiClose:
    ExitApp
Return

; The same as Done in the Auto tab, but nobody is there: no boxes, and without internet it tries again
RestartGo:
    SetTimer, RestartTick, Off
    Gui, Back:Destroy
    Gui, 1:Default
    If (AutoBusy)
        Return

    AutoBusy := true, RestartTry := 0
    EnvSet, KIYOKO_BACK, %BackAfter%

    Loop
    {
        Notify("Getting Auto from the server")
        LicFolder := IsFunc("DEV_AutoFolder") ? Func("DEV_AutoFolder").Call() : "" ; only on the PC of the owner
        RestartOver := true ; when it works this one closes, and the new one goes on
        LicSaid := LIC_StartAuto(SavedKey, LicFolder)
        RestartOver := false
        If (RS_IsNo(LicSaid))
            Break

        RestartWait := Min(300, 15 * 2 ** Min(RestartTry, 5)), RestartTry++
        Notify(LicSaid), Notify("Trying again in " WH_Short(RestartWait * 1000))
        Sleep, % RestartWait * 1000
    }

    AutoBusy := false
    EnvSet, KIYOKO_BACK
    RS_GiveUp("Auto could not go on", LicSaid)
Return

; Trying again does not help: the key does not work anymore or the macro is too old
RS_IsNo(said) {
    For _, why in ["not found", "revoked", "in use on another PC", "other game"]
        If (said = LIC_Text(why))
            Return true
    Return InStr(said, "The new Auto needs") = 1
}

; Tells it on Discord and shows the normal window
RS_GiveUp(title, text) {
    global WH_S
    RS_Clear(), Notify(text)
    IniRead, name, %SetFile%, Data, Auto, %A_Space%
    WH_Start(StrSplit(name, ",")[1], true), WH_S.hello := true ; else it says that it started
    WH_Event(title, text, 0xE5484D, true, ""), WH_End()
    Gui, 1:Show, w480 h300
}
