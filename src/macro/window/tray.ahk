; ============================================================
; macro/window/tray.ahk
; The icon next to the clock and its menu.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Building it
; ------------------------------------------------------------

BuildTray:
    Menu, Tray, Icon, assets\logos\macro\logo_tray.ico,, 1 ; 1 = AutoHotkey does not put its own icon there in a pause

    ; The right click menu. 2 = what runs, 5 = Pause or Continue, TrayLook changes them right before the menu shows
    Menu, Tray, Tip, Kiyoko's Mighty Omega Macro
    Menu, Tray, NoStandard
    Menu, Tray, Add, Kiyoko's Mighty Omega Macro %Version%, TrayPause
    Menu, Tray, Disable, 1&
    Menu, Tray, Add, Not started, TrayPause
    Menu, Tray, Disable, 2&
    Menu, Tray, Add
    Menu, Tray, Add, Restart, TrayRestart
    Menu, Tray, Add, Pause`tK, TrayPause
    Menu, Tray, Disable, 5&
    Menu, Tray, Add, Close`tJ, TrayClose
    OnMessage(0x404, "TrayLook")
Return

; ------------------------------------------------------------
; The icon
; ------------------------------------------------------------

; Grey while it is paused after the first K, like in PvP, in the tray and on the taskbar. LogHover calls it 10 times a second, because AHK timers
; stand still in a pause. sure = called right after K or the menu, then the end of the pause counts at once
TrayIcon(sure := false) {
    global MainHwnd, KWait
    static grey := false, looks := 0, pics := {}
    now := A_IsPaused and !KWait ? true : false

    If (now = grey) {
        looks := 0
        Return
    }

    If (!now and !sure and ++looks < 3) ; a hotkey can look like the end of the pause for a moment
        Return

    grey := now, looks := 0
    file := "assets\logos\macro\logo_tray" (grey ? "_off" : "") ".ico"
    Menu, Tray, Icon, %file%,, 1

    ; the taskbar keeps the picture from the start, so the window gets the new one too (0 = small, 1 = big). It is gone after the start
    If (!DllCall("IsWindow", "Ptr", MainHwnd))
        Return

    For k, size in {0: 16, 1: 32} {
        If (!pics[file, k])
            pics[file, k] := DllCall("LoadImage", "Ptr", 0, "Str", file, "UInt", 1, "Int", size, "Int", size, "UInt", 0x10, "Ptr")
        DllCall("SendMessage", "Ptr", MainHwnd, "UInt", 0x80, "Ptr", k, "Ptr", pics[file, k])
    }
}

; ------------------------------------------------------------
; The menu
; ------------------------------------------------------------

; Double click on the tray icon: the window opens or minimizes, after the start it is gone and nothing happens.
; Right click: the whole macro stands still while the menu is open
TrayLook(wParam, lParam) {
    global WH_S, AutoWalk, TrayStopped, MainHwnd
    static now2 := "Not started", now5 := "Pause`tK"

    If (lParam = 0x203 and MainHwnd and WinExist("ahk_id " MainHwnd)) {
        WinGet, Small, MinMax, ahk_id %MainHwnd%
        If (Small = -1)
            WinActivate, ahk_id %MainHwnd%
        else
            WinMinimize, ahk_id %MainHwnd%
    }

    If (lParam != 0x205)
        Return

    TrayDuraOff()

    Process, Exist
    Box := WinExist("ahk_class #32770 ahk_pid " ErrorLevel), Runs := IsObject(WH_S) and WH_S.name != ""
    text := !Runs ? "Not started" : (AutoWalk ? "Auto, " : "") WH_S.name ", " (TrayStopped ? "stopped" : WH_Time(A_TickCount - WH_S.begin) (A_IsPaused ? ", paused" : ""))
    If (text != now2)
        Menu, Tray, Rename, 2&, %text%
    now2 := text, text := A_IsPaused ? "Continue`tK" : "Pause`tK"
    If (text != now5)
        Menu, Tray, Rename, 5&, %text%
    now5 := text
    Menu, Tray, % Runs and !TrayStopped and !Box ? "Enable" : "Disable", 5&
}

; Durability: nobody watches the HP in a pause. Stops it with a click in the game, then the mouse goes back
TrayDuraOff() {
    global DuraOn
    If (!DuraOn)
        Return
    VarSetCapacity(p, 8, 0), DllCall("GetCursorPos", "Ptr", &p), c := HUD_Client(HUD_Window())
    HUD_Click(Round(c.w * 0.125), Round(c.h * 0.8))
    DllCall("SetCursorPos", "Int", NumGet(p, 0, "Int"), "Int", NumGet(p, 4, "Int")), DuraOn := false
}

TrayPause:
    If (A_IsPaused) {
        WinActivate, % "ahk_id " HUD_Window() ; nothing is pressed when the game is not in front
        Pause, Off
        Func("AU_LockPause").Call(false)
        TrayIcon(true)
    } else {
        Pause, On, 1
        Gosub, TrayKeys
    }
Return

TrayKeys:
    If (RunOn)
        Sendinput, % sw("w", "up")sw("s", "up")sw("left", "up")sw("right", "up")sw("a", "up")sw("d", "up")
    RunOn := false
Return

TrayRestart:
    Gosub, TrayKeys
    If (AutoMode)
        LIC_BackToApp()
    Reload
Return

TrayClose:
    If (RD_Stay())
        Return
    Gosub, TrayKeys
ExitApp
