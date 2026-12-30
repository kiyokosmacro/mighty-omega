; ============================================================
; cook/window/tray.ahk
; The icon next to the clock and its right click menu.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Building it
; ------------------------------------------------------------

BuildTray:
    Menu, Tray, Icon, assets\logos\cook\logo_tray.ico,, 1 ; 1 = AutoHotkey does not put its own icon there in a pause
    Menu, Tray, Tip, Kiyoko's AutoCook

    ; 2 = what it cooks, 5 = Pause or Continue, TrayLook changes them right before the menu shows
    Menu, Tray, NoStandard
    Menu, Tray, Add, Kiyoko's AutoCook %Version%, TrayPause
    Menu, Tray, Disable, 1&
    Menu, Tray, Add, Not started, TrayPause
    Menu, Tray, Disable, 2&
    Menu, Tray, Add
    Menu, Tray, Add, Restart, TrayRestart
    Menu, Tray, Add, Pause`tK, TrayPause
    Menu, Tray, Disable, 5&
    Menu, Tray, Add, Close`tJ, GuiClose
    OnMessage(0x404, "TrayLook")
Return

; ------------------------------------------------------------
; The icon
; ------------------------------------------------------------

; Grey while it is paused, in the tray and on the taskbar. LogHover calls it 10 times a second, because AHK timers stand still in a pause.
; sure = called right after K or the menu, then the end of the pause counts at once
TrayIcon(sure := false) {
    global MainHwnd
    static grey := false, looks := 0
    now := A_IsPaused and !KWait ? true : false

    If (now = grey) {
        looks := 0
        Return
    }

    If (!now and !sure and ++looks < 3) ; a hotkey can look like the end of the pause for a moment
        Return

    grey := now, looks := 0
    Menu, Tray, Icon, % "assets\logos\cook\logo_tray" (grey ? "_off" : "") ".ico",, 1
}

; ------------------------------------------------------------
; The menu
; ------------------------------------------------------------

; Double click: the window opens or minimizes, not while it cooks. Right click: the menu, everything stands still while it is open
TrayLook(wParam, lParam) {
    global MainHwnd
    static now2 := "Not started", now5 := "Pause`tK"

    If (lParam = 0x203 and Cooking = "") {
        WinGet, small, MinMax, ahk_id %MainHwnd%
        If (small = -1)
            WinActivate, ahk_id %MainHwnd%
        Else
            WinMinimize, ahk_id %MainHwnd%
    }

    If (lParam != 0x205)
        Return

    text := Cooking = "" ? "Not started" : Cooking (A_IsPaused and !KWait ? ", paused" : "")
    If (text != now2)
        Menu, Tray, Rename, 2&, %text%
    now2 := text, text := A_IsPaused and !KWait ? "Continue`tK" : "Pause`tK"
    If (text != now5)
        Menu, Tray, Rename, 5&, %text%
    now5 := text
    Menu, Tray, % KWait ? "Disable" : "Enable", 5&
}

TrayPause:
    If (A_IsPaused) {
        WinActivate, ahk_exe RobloxPlayerBeta.exe ; nothing is pressed when the game is not in front
        Pause, Off
        TrayIcon(true)
    } Else
        Pause, On, 1
Return

TrayRestart:
    Reload
Return
