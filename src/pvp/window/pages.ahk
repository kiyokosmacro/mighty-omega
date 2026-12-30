; ============================================================
; pvp/window/pages.ahk
; Shows one page and hides the others.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

ShowPage(name) {
    If (name = Page)
        Return
    Page := name, HoldDraw()
    ShowTitle(Paused ? "paused while a macro runs" : "")
    For p, list in Pages
        For _, c in list
            GuiControl, % p = name ? "1:Show" : "1:Hide", %c%
    If (name = "Macros" and Macros.Length() > 8)
        PlaceRows()
    DrawNow()
}

; the line on top of the box, with a short note behind the name
ShowTitle(note) {
    static titles := {Home: Chr(0x1F3E1) " Home", Macros: Chr(0x1F5E1) " Macros", Settings: Chr(0x2699) " Settings"}
    GuiControl, 1:, Title, % titles[Page] (note = "" ? "" : " - " note)
}

; A page is hundreds of small changes: HoldDraw stops the drawing, DrawNow at the end draws the page once, or it flashes.
; No timer for DrawNow: it would run in the middle of the changes. true = this call has stopped it
HoldDraw() {
    global MainHwnd, DrawHeld
    If (DrawHeld or !DllCall("IsWindowVisible", "Ptr", MainHwnd)) ; drawing again would show a hidden window
        Return false
    DllCall("LockWindowUpdate", "Ptr", MainHwnd) ; not WM_SETREDRAW: the window counts as hidden then and its taskbar icon flashes
    Return DrawHeld := true
}

DrawNow() {
    global MainHwnd, DrawHeld
    If (!DrawHeld)
        Return
    DrawHeld := false
    DllCall("LockWindowUpdate", "Ptr", 0)
    ; only the page, the icons on the left and the logo stay as they are
    VarSetCapacity(rc, 16, 0), DllCall("GetClientRect", "Ptr", MainHwnd, "Ptr", &rc), NumPut(62, rc, 0, "Int"), NumPut(28, rc, 4, "Int")
    DllCall("RedrawWindow", "Ptr", MainHwnd, "Ptr", &rc, "Ptr", 0, "UInt", 0x185)
}
