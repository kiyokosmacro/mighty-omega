; ============================================================
; macro/game/mouse/click.ahk
; Clicking in the game, and keeping the mouse where it was.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

HUD_Click(x, y, fast := false) {
    hwnd := HUD_Window()
    if (!hwnd)
        return

    if (!HUD_Front()) {
        WinActivate, ahk_id %hwnd%
        Sleep, 200
        if (!HUD_Front())
            return
    }

    c := HUD_Client(hwnd), old := A_CoordModeMouse
    CoordMode, Mouse, Screen
    MouseMove, % c.x + x - 3, % c.y + y, % fast ? 0 : 2
    Sleep, % fast ? 25 : 60
    MouseMove, % c.x + x, % c.y + y, % fast ? 0 : 2  ; Roblox ignores a click without a real move first
    Sleep, % fast ? 25 : 60
    if (HUD_Front())
        Click
    CoordMode, Mouse, %old%
}

; Puts the mouse back when it was moved away from this spot (client pixels). Two moves like in HUD_Click: after one jump the game
; can think that the mouse is still on the old button, and then every click goes there. again = also when it is there already
HUD_KeepMouse(x, y, again := false) {
    hwnd := HUD_Window()
    if (!hwnd or !WinActive("ahk_id " hwnd))
        return
    c := HUD_Client(hwnd), old := A_CoordModeMouse
    CoordMode, Mouse, Screen
    MouseGetPos, mx, my
    if (again or Abs(mx - c.x - x) > 2 or Abs(my - c.y - y) > 2) {
        MouseMove, % c.x + x - 3, % c.y + y, 0
        Sleep, 25
        MouseMove, % c.x + x, % c.y + y, 0
        Sleep, 25
    }
    CoordMode, Mouse, %old%
}
