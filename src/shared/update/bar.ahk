; ============================================================
; shared/update/bar.ahk
; The bar below the window with Restart and Later.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; The bar below the window, "" = hide it
; It is a window of its own: changing the size or the shape of the main window makes Windows draw all of it again, that flashed
UP_Bar(text) {
    global UP
    static ready := false
    UP.bar := text
    If (!ready) {
        ready := true
        For _, msg in [0x3, 0x5, 0x18] ; the main window moves, minimizes, shows or hides: the bar goes with it
            OnMessage(msg, Func("UP_Follow"))
    }
    UP_Place()
}

UP_Follow(wParam, lParam, msg, hwnd) {
    global MainHwnd
    If (hwnd != MainHwnd)
        Return
    If (msg = 0x3)
        UP_Place()
    Else ; Windows is not done with it yet
        SetTimer, UP_Place, -10
}

UP_Place() {
    global UP, MainHwnd, UpBarHwnd, UpdateText, UpTextHwnd
    static shown := ""

    there := DllCall("IsWindow", "Ptr", UpBarHwnd)

    If (UP.bar = "" or !DllCall("IsWindowVisible", "Ptr", MainHwnd) or DllCall("IsIconic", "Ptr", MainHwnd)) {
        If (there)
            Gui, UpBar:Hide
        Return
    }

    VarSetCapacity(r, 16, 0), DllCall("GetWindowRect", "Ptr", MainHwnd, "Ptr", &r)
    x := NumGet(r, 0, "Int"), y := NumGet(r, 12, "Int"), w := NumGet(r, 8, "Int") - x
    macro := UP.app != "pvp", over := macro ? 4 : 1 ; it lies a bit over the main window: over its round corners, or over its border

    If (!there) {
        shown := ""
        Gui, UpBar:New, % "+Owner" MainHwnd " +AlwaysOnTop -DPIScale -Caption +HwndUpBarHwnd +E0x2000000" (macro ? "" : " +Border"), Update
        Gui, UpBar:Font, s8 cBlack, Consolas
        If (macro)
            Gui, UpBar:Add, Progress, x0 y4 w%w% h1 Background646464
        top := macro ? 11 : 6
        Gui, UpBar:Add, Text, % "x14 y" top " w" w - 145 " h28 vUpdateText HwndUpTextHwnd"
        Gui, UpBar:Add, Button, % "x" w - 130 " y" top + 2 " w64 h24 gUpdateButton", Restart
        Gui, UpBar:Add, Button, % "x" w - 62 " y" top + 2 " w50 h24 gUpdateLater", Later
        UI_Fit(UpBarHwnd)
        If (macro) ; round corners, only at the bottom
            DllCall("SetWindowRgn", "Ptr", UpBarHwnd, "Ptr", DllCall("CreateRoundRectRgn", "Int", 0, "Int", -20, "Int", w, "Int", 46, "Int", 6, "Int", 6, "Ptr"), "Int", 0)
    }

    If (shown != UP.bar) {
        GuiControl, UpBar:, UpdateText, % shown := UP.bar
        tall := UP_TextHeight(UpTextHwnd, UP.bar, w - 145)
        GuiControl, UpBar:Move, UpdateText, % "y" (macro ? 25 : 20) - tall // 2 " h" tall ; the middle of the buttons, for one line and for two
    }
    DllCall("SetWindowPos", "Ptr", UpBarHwnd, "Ptr", 0, "Int", x, "Int", y - over, "Int", w, "Int", macro ? 46 : 43, "UInt", 0x54)
}

; How high a text is with this font and width
UP_TextHeight(hwnd, text, width) {
    font := DllCall("SendMessage", "Ptr", hwnd, "UInt", 0x31, "Ptr", 0, "Ptr", 0, "Ptr") ; the bar is still hidden the first time, the command SendMessage does not find it then
    dc := DllCall("GetDC", "Ptr", hwnd, "Ptr"), old := DllCall("SelectObject", "Ptr", dc, "Ptr", font, "Ptr")
    VarSetCapacity(r, 16, 0), NumPut(width, r, 8, "Int")
    DllCall("DrawText", "Ptr", dc, "Str", text, "Int", -1, "Ptr", &r, "UInt", 0x410) ; only measures, breaks at words
    DllCall("SelectObject", "Ptr", dc, "Ptr", old), DllCall("ReleaseDC", "Ptr", hwnd, "Ptr", dc)
    Return NumGet(r, 12, "Int")
}
