; ============================================================
; shared/window/front.ahk
; Makes sure the window has the focus after it opened.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; A window that opened without the focus was never used for Windows, so it comes last in Alt+Tab
FrontSoon() {
    SetTimer, FrontNow, -300
}

FrontNow() {
    global MainHwnd
    WinGet, small, MinMax, ahk_id %MainHwnd%
    If (small = 0 and DllCall("IsWindowVisible", "Ptr", MainHwnd) and DllCall("GetForegroundWindow", "Ptr") != MainHwnd)
        WinActivate, ahk_id %MainHwnd%
}
