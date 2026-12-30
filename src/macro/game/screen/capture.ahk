; ============================================================
; macro/game/screen/capture.ahk
; Takes pictures of the Roblox window and reads single pixels.
; Nothing in this folder uses fixed coordinates or .bmp files. If a game update changes the UI, this is the folder to fix.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The window
; ------------------------------------------------------------

; GameHwnd = the window Auto plays in, only Auto sets it. Is that one gone, another account is no replacement
HUD_Window() {
    global GameHwnd
    if (GameHwnd)
        return WinExist("ahk_id " GameHwnd) ? GameHwnd : 0

    WinGet, hwnd, ID, ahk_exe RobloxPlayerBeta.exe
    WinGet, proc, ProcessName, A
    if (proc = "RobloxPlayerBeta.exe")  ; with two accounts open, use the focused one
        WinGet, hwnd, ID, A
    return hwnd
}

HUD_Client(hwnd) {
    VarSetCapacity(rc, 16, 0), VarSetCapacity(pt, 8, 0)
    DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &rc)
    DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", &pt)
    return {x: NumGet(pt, 0, "Int"), y: NumGet(pt, 4, "Int"), w: NumGet(rc, 8, "Int"), h: NumGet(rc, 12, "Int")}
}

; Is Roblox in front? No key and no click without it, or they land in another window when the game closes
HUD_Front() {
    global GameHwnd
    if (GameHwnd)
        return WinActive("ahk_id " GameHwnd) ? true : false
    return WinActive("ahk_exe RobloxPlayerBeta.exe") ? true : false
}

; ------------------------------------------------------------
; Pictures
; ------------------------------------------------------------

HUD_NewSurface(w, h) {
    VarSetCapacity(bi, 40, 0)
    NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int")
    NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
    dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr"), p := 0
    bmp := DllCall("CreateDIBSection", "Ptr", dc, "Ptr", &bi, "UInt", 0, "Ptr*", p, "Ptr", 0, "UInt", 0, "Ptr")
    if (!bmp) {
        DllCall("DeleteDC", "Ptr", dc)
        return ""
    }

    old := DllCall("SelectObject", "Ptr", dc, "Ptr", bmp, "Ptr")
    return {p: p, w: w, h: h, dc: dc, bmp: bmp, old: old}
}

; The game makes its menus and bars as big as they fit in 16:9: by the height on a wide screen, by the width on a high one
; (seen from 1920x638 to 1280x960). So sizes come from here, only places at the edge from s.w and s.h. 16:9 = the same as those
HUD_FitW(s) {
    w := s.cw ? s.cw : s.w, wide := (s.ch ? s.ch : s.h) * 16 / 9
    return wide < w * 0.98 ? wide : w
}

HUD_FitH(s) {
    h := s.ch ? s.ch : s.h, tall := (s.cw ? s.cw : s.w) * 9 / 16
    return tall < h * 0.98 ? tall : h
}

; Captures the top-left part of the Roblox client area (fw/fh = fraction of its size).
HUD_Grab(fw := 1, fh := 1) {
    hwnd := HUD_Window()
    if (!hwnd)
        return ""

    c := HUD_Client(hwnd)
    if (c.w < 200 or c.h < 150)  ; minimized
        return ""

    s := HUD_NewSurface(Floor(c.w * fw), Floor(c.h * fh))
    if (!s)
        return ""

    s.hwnd := hwnd, s.cw := c.w, s.ch := c.h
    screen := DllCall("GetDC", "Ptr", 0, "Ptr")
    DllCall("BitBlt", "Ptr", s.dc, "Int", 0, "Int", 0, "Int", s.w, "Int", s.h, "Ptr", screen, "Int", c.x, "Int", c.y, "UInt", 0xCC0020)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", screen)
    DllCall("GdiFlush")
    return s
}

; The slots, the bag and the player list get bigger with the scaling of Windows, everything else in the game does not (seen at 125 %).
; HUD_GrabUI gives the picture as if it was 100 %, so places in it have to go through HUD_UI() before the mouse goes there
HUD_UI() {
    return A_ScreenDPI = 96 ? 1 : A_ScreenDPI / 96
}

HUD_GrabUI() {
    s := HUD_Grab(), k := HUD_UI()
    if (!s or k = 1)
        return s

    small := HUD_Shrink(s, k)
    HUD_Free(s)
    return small
}

HUD_Shrink(s, k) {
    t := HUD_NewSurface(Round(s.w / k), Round(s.h / k))
    if (!t)
        return ""

    t.hwnd := s.hwnd, t.cw := t.w, t.ch := t.h
    DllCall("SetStretchBltMode", "Ptr", t.dc, "Int", 4), DllCall("SetBrushOrgEx", "Ptr", t.dc, "Int", 0, "Int", 0, "Ptr", 0) ; 4 = smooth
    DllCall("StretchBlt", "Ptr", t.dc, "Int", 0, "Int", 0, "Int", t.w, "Int", t.h, "Ptr", s.dc, "Int", 0, "Int", 0, "Int", s.w, "Int", s.h, "UInt", 0xCC0020)
    DllCall("GdiFlush")
    return t
}

HUD_Free(s) {
    if (!IsObject(s))
        return
    DllCall("SelectObject", "Ptr", s.dc, "Ptr", s.old, "Ptr")
    DllCall("DeleteObject", "Ptr", s.bmp), DllCall("DeleteDC", "Ptr", s.dc)
}

; ------------------------------------------------------------
; Pixels
; ------------------------------------------------------------

HUD_Px(s, x, y) {
    if (x < 0 or y < 0 or x >= s.w or y >= s.h)
        return 0
    return NumGet(s.p + 0, (y * s.w + x) * 4, "UInt") & 0xFFFFFF
}

HUD_IsWhite(c, t := 170) {
    return ((c >> 16) >= t and ((c >> 8) & 255) >= t and (c & 255) >= t)
}
