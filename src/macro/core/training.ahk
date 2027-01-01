; ============================================================
; macro/core/training.ahk
; Start and stop of every training.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

CheckVars(i, type) {  ; the boxes are looked at before, see AllChosen
    global au2, mu2, RunMode

    If (OthersTrain()) {
        MsgBox, 262192, Kiyoko's Mighty Omega Macro, AutoCook is cooking right now. Both need your mouse, so stop that one first.
        Gosub, TrayRestart
        Loop
            Sleep, 1000
    }

    for _, v in i {
        if (!v) {
            MsgBox,,Kiyoko's Mighty Omega Macro, You must choose your settings for %type%
            ExitApp
        }

        Item .= v ","
    }

    StringTrimRight, Item, Item, 1
    IniWrite, %Item%, %SetFile%, Data, %type%
    names := {Treadmill: "Treadmill", Weight: "Weight", StrikePower: "Striking Power", StrikeSpeed: "Strike Speed", Durability: "Solo Durability", Muscle: mu2, AutoRun: RunMode, Auto: au2}
    WH_Start(names[type], type = "Auto"), TrainingMark(true)
}

; Done was clicked and Roblox is closed: opens the game. false = it did not open, the window of the macro stays then
OpenRoblox() {
    static opening := false
    If WinExist("ahk_exe RobloxPlayerBeta.exe")
        Return true
    If (opening) ; clicked again
        Return false

    opening := true
    Notify("Opening Mighty Omega. Click Play, go to your training and press K.")
    Try
        Run, roblox://experiences/start?placeId=4878988249
    WinWait, ahk_exe RobloxPlayerBeta.exe,, 90
    opening := false

    If WinExist("ahk_exe RobloxPlayerBeta.exe")
        Return true
    MsgBox, 262192, Kiyoko's Mighty Omega Macro, Could not open Roblox. Open it yourself, then click Done again.
    Return false
}

; Closes only the Roblox he trained on, another account that is open next to it stays. true = it is closed
LeaveRoblox() {
    global GameHwnd, PlayHwnd ; GameHwnd = Auto, PlayHwnd = the other trainings

    hwnd := GameHwnd ? GameHwnd : PlayHwnd
    If (!hwnd or !WinExist("ahk_id " hwnd)) { ; that window is gone. Only one open = it has to be that one
        WinGet, all, List, ahk_exe RobloxPlayerBeta.exe
        If (all != 1)
            Return all = 0
        hwnd := all1
    }

    WinGet, pid, PID, ahk_id %hwnd%
    If (!pid)
        Return false
    Process, Close, %pid%
    Process, WaitClose, %pid%, 5
    Return !ErrorLevel
}

; Every stop ends here: writes it in the log, pings, does the Leave setting and tells why in a box.
; The macro stays open so the log can be read, J closes it.
StopMacro(reason, leave := "", pics := "shot", title := "") {
    global Tagfunc, RunOn, DuraOn, TMOn, WH_S, TrayStopped := true
    If (Tagfunc)
        SetTimer, %Tagfunc%, Off
    KeyK(false) ; nothing left to pause
    SendInput, % sw("w", "up")sw("s", "up")
    RunOn := false, DuraOn := false, TMOn := false
    CoordMode, Pixel, Window
    Finished := InStr(reason, "Body fatigue is ") = 1 or reason = "Your plan is done."
    If (Finished and reason != "Your plan is done.") ; its sessions are counted already
        WH_Count("Sessions", WH_S.name)
    After := leave = "Exit Roblox" ? "`nClosing Roblox." : leave = "Shutdown" ? "`nShutting down your PC." : ""
    Notify(reason), WH_Event(title != "" ? title : Finished ? "Finished" : "The macro stopped", reason After, title != "" ? 0xE5484D : Finished ? 0x4A90D9 : 0xE0A13A, true, pics, WH_Total()), WH_End()
    RS_Clear() ; it is over, so a restart does not start it again
    Sleep, 1000
    Switch leave {
        case "Exit Roblox": {
            While (InCombat())
                Sleep, 500
            Notify(LeaveRoblox() ? "Roblox closed" : "Could not close Roblox")
        }

        case "Shutdown": {
            Notify("Shutting down the PC")
            WH_Flush(20000) ; the last message has to be out first
            Shutdown, 5
        }
    }

    Notify("Macro has been stopped"), TrainingMark(false)
    If (leave != "Shutdown")
        MsgBox, % Finished ? 262208 : 262192, Kiyoko's Mighty Omega Macro, % reason "`n`nThe macro stopped. The log stays open, press J to close it."
    Loop
        Sleep, 1000
}

; Done was clicked: is something chosen in every box? The window stays open, the message is in front of it
AllChosen(boxes*) {
    for _, box in boxes {
        GuiControlGet, now, 1:, %box%
        If (now != "")
            Continue

        Gui, 1:+OwnDialogs
        MsgBox, 48, Kiyoko's Mighty Omega Macro, Choose something in every box first.
        Return false
    }

    Return true
}
