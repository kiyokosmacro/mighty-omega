; ============================================================
; shared/window/minimize.ahk
; Minimize without taking the focus from the game: else Roblox lets go of W and he stops running.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; A click on a window brings it to the front before the window can say no. With the style "no activate" it stays in the
; back, but Windows takes such a window out of Alt+Tab and the taskbar. So the main window stays normal, and while the
; mouse is on the line a small invisible window with that style lies on top of it and gets the click

; In BuildWindow. button = the HWND of the line at the top right
MiniSetup(button) {
    global MainHwnd, MiniLine := button, MiniOver
    Gui, MiniOver:-Caption -DPIScale +ToolWindow +AlwaysOnTop +Owner%MainHwnd% +E0x8080000 +HwndMiniOver
    Gui, MiniOver:Show, NA Hide w24 h20, Minimize
    DllCall("SetLayeredWindowAttributes", "Ptr", MiniOver, "UInt", 0, "UChar", 1, "UInt", 2) ; 1 of 255, can not be seen but gets clicks
    OnMessage(0x200, Func("MiniMove")), OnMessage(0x2A3, Func("MiniLeave")), OnMessage(0x201, Func("MiniPress"))
}

MiniMove(wParam, lParam, msg, hwnd) {
    global MiniLine, MiniOver
    static track
    If (hwnd = MiniOver) { ; Windows sends 0x2A3 when the mouse leaves it. Not earlier: before the mouse is on it that comes at once, and it flickers
        VarSetCapacity(track, 24, 0), NumPut(24, track, 0, "UInt"), NumPut(2, track, 4, "UInt"), NumPut(MiniOver, track, 8, "Ptr")
        DllCall("TrackMouseEvent", "Ptr", &track)
    }
    If (hwnd != MiniLine)
        Return

    VarSetCapacity(rc, 16, 0), DllCall("GetWindowRect", "Ptr", MiniLine, "Ptr", &rc)
    x := NumGet(rc, 0, "Int"), y := NumGet(rc, 4, "Int")
    DllCall("SetWindowPos", "Ptr", MiniOver, "Ptr", -1, "Int", x, "Int", y, "Int", NumGet(rc, 8, "Int") - x, "Int", NumGet(rc, 12, "Int") - y, "UInt", 0x50)
    SetTimer, MiniGone, 100
}

MiniGone() { ; the mouse was so fast that it never got on it
    global MiniOver
    VarSetCapacity(pt, 8, 0), DllCall("GetCursorPos", "Ptr", &pt)
    If (DllCall("WindowFromPoint", "Int64", NumGet(pt, 0, "Int64"), "Ptr") = MiniOver)
        Return
    SetTimer, MiniGone, Off
    DllCall("ShowWindow", "Ptr", MiniOver, "Int", 0)
}

MiniLeave(wParam, lParam, msg, hwnd) {
    global MiniOver
    If (hwnd = MiniOver)
        DllCall("ShowWindow", "Ptr", MiniOver, "Int", 0)
}

MiniPress(wParam, lParam, msg, hwnd) {
    global MainHwnd, MiniOver
    If (hwnd != MiniOver)
        Return
    DllCall("ShowWindow", "Ptr", MiniOver, "Int", 0)
    MiniWindow(MainHwnd)
}

; Is the window in front, Windows has to give the focus to the next one. Else nothing else changes
MiniWindow(window) {
    If (DllCall("GetForegroundWindow", "Ptr") = window)
        WinMinimize, ahk_id %window%
    Else
        DllCall("ShowWindow", "Ptr", window, "Int", 7)
}
