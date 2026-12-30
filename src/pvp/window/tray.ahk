; ============================================================
; pvp/window/tray.ahk
; The icon next to the clock and its menu.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildTray:
    Menu, Tray, Icon, % Logos "logo_tray_off.ico"
    Menu, Tray, Tip, Kiyoko's PvP
    Menu, Tray, NoStandard
    Menu, Tray, Add, Kiyoko's PvP %Version%, OpenWindow
    Menu, Tray, Disable, 1&
    ; no list of the macros in here, it would get longer with every new one
    Menu, Tray, Add
    Menu, Tray, Add, Open, OpenWindow
    Menu, Tray, Add, Close, CloseApp
    OnMessage(0x404, "TrayClick")
Return

; Double click on the icon opens the window, again puts it away
TrayClick(wParam, lParam) {
    global MainHwnd, ToTray
    If (lParam != 0x203)
        Return
    WinGet, small, MinMax, ahk_id %MainHwnd%
    If (!DllCall("IsWindowVisible", "Ptr", MainHwnd) or small = -1)
        Gui, 1:Show
    Else If (ToTray = 1)
        Gui, 1:Hide
    Else
        Gui, 1:Minimize
}

OpenWindow:
    Gui, 1:Show
Return

CloseApp:
ExitApp
