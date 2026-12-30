; ============================================================
; shared/window/scaling.ahk
; Our windows on a PC with 125 % or 150 % in the Windows settings.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Windows makes the letters bigger there but not our boxes, so the text would not fit. Gives every control of a window the
; letters of 100 %. Again after GuiControl, Font. Does nothing at 100 %
UI_Fit(win) {
    static ours := {}, made := {}
    If (A_ScreenDPI = 96)
        Return

    hwnd := DllCall("GetWindow", "Ptr", win, "UInt", 5, "Ptr") ; the first control
    While (hwnd) {
        font := DllCall("SendMessage", "Ptr", hwnd, "UInt", 0x31, "Ptr", 0, "Ptr", 0, "Ptr")
        If (font and !ours[font]) {
            If (!made[font]) {
                VarSetCapacity(lf, 92, 0), DllCall("GetObject", "Ptr", font, "Int", 92, "Ptr", &lf)
                size := Round(Abs(NumGet(lf, 0, "Int")) * 72 / A_ScreenDPI)
                NumPut(-Round(size * 96 / 72), lf, 0, "Int")
                made[font] := DllCall("CreateFontIndirect", "Ptr", &lf, "Ptr"), ours[made[font]] := true
            }
            UI_FitText(hwnd, font, made[font])
            DllCall("SendMessage", "Ptr", hwnd, "UInt", 0x30, "Ptr", made[font], "Ptr", 1, "Ptr")
        }
        hwnd := DllCall("GetWindow", "Ptr", hwnd, "UInt", 2, "Ptr")
    }
}

; A text that was made as big as its letters gets smaller with them, one with a size of its own stays
UI_FitText(hwnd, font, new) {
    VarSetCapacity(class, 120), DllCall("GetClassName", "Ptr", hwnd, "Str", class, "Int", 60)
    VarSetCapacity(text, 1024), DllCall("GetWindowText", "Ptr", hwnd, "Str", text, "Int", 500)
    If (class != "Static" or (DllCall("GetWindowLong", "Ptr", hwnd, "Int", -16) & 0x1F) = 3) ; 3 = a picture
        Return

    text := text = "" ? "x" : text
    VarSetCapacity(r, 16, 0), DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &r), w := NumGet(r, 8, "Int"), h := NumGet(r, 12, "Int")
    For _, width in [9999, w] { ; its own width and height, or only the height
        UI_TextSize(hwnd, font, text, width, wide, tall)
        If (h != tall or (width = 9999 and w != wide))
            Continue

        UI_TextSize(hwnd, new, text, width, wide, tall)
        DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", 0, "Int", 0, "Int", 0, "Int", width = 9999 ? wide : w, "Int", tall, "UInt", 0x16)
        Return
    }
}

UI_TextSize(hwnd, font, text, width, ByRef w, ByRef h) {
    dc := DllCall("GetDC", "Ptr", hwnd, "Ptr"), old := DllCall("SelectObject", "Ptr", dc, "Ptr", font, "Ptr")
    VarSetCapacity(r, 16, 0), NumPut(width, r, 8, "Int")
    DllCall("DrawText", "Ptr", dc, "Str", text, "Int", -1, "Ptr", &r, "UInt", 0x450) ; only measures, breaks at words
    DllCall("SelectObject", "Ptr", dc, "Ptr", old), DllCall("ReleaseDC", "Ptr", hwnd, "Ptr", dc)
    w := NumGet(r, 8, "Int"), h := NumGet(r, 12, "Int")
}

; The scaling was changed, but Windows still gives us the old one. All places on the screen would be wrong then
UI_Changed() {
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr") ; only like this Windows says the real one
    If (ErrorLevel or !old)
        Return false

    screen := DllCall("MonitorFromPoint", "Int64", 0, "UInt", 1, "Ptr"), x := 0, y := 0
    DllCall("shcore\GetDpiForMonitor", "Ptr", screen, "Int", 0, "UInt*", x, "UInt*", y)
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    Return x and x != A_ScreenDPI
}
