; ============================================================
; macro/game/hud/players.ahk
; The player list in the top right.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

HUD_Players(empty := false) {
    s := HUD_GrabUI()
    if (!s)
        return ""
    r := HUD_FindPlayers(s, empty)
    HUD_Free(s)
    return r
}

; The list at the top right has the same size in every window and sits against the right
; edge: names 254 to 63 px from it, the square behind a name 43 px from it.
; Returns {rows: [y of every name], lines: [text per line]}, or "" when the list is closed.
; empty = also when it is open without names in sight (scrolled past the last one), rows is empty then
HUD_FindPlayers(s, empty := false) {
    bands := [], lines := [], start := "", quiet := 0, y := 55, end := Min(s.h - 90, 700)

    while (y < end) {
        n := 0, x := s.w - 246, dark := 0

        while (x < s.w - 66) {
            c := NumGet(s.p + 0, (y * s.w + x) * 4, "UInt") & 0xFFFFFF, g := (c >> 8) & 255
            if (g < 145)
                dark := x
            else if (g >= 215 and x - dark <= 4 and HUD_IsWhite(c, 215))  ; white right next to dark = a letter
                n++
            x++
        }

        lines.Push(n)

        if (n >= 3) {
            if (start = "")
                start := y
            last := y, quiet := 0
        } else if (start != "" and ++quiet > 2) {
            if (last - start >= 8 and last - start <= 24)
                bands.Push((start + last) / 2)
            start := "", quiet := 0
        }

        y++
    }

    ; "Players: 8" first, then names 36 px apart. The first name can be anywhere after scrolling.
    for i, label in bands {
        if (label > 130)
            break

        rows := [], at := ""

        Loop, % bands.Length() - i
        {
            b := bands[i + A_Index]
            if (at = "" ? (b - label < 18 or b - label > 66) : Abs(b - at - 36.5) > 6)
                break

            rows.Push(Round(b)), at := b
        }

        if (rows.Length())
            return {rows: rows, lines: lines}
    }

    return empty and bands.Length() and bands[1] <= 130 ? {rows: [], lines: lines} : ""
}

HUD_HoverPlayer(y) {
    c := HUD_Client(HUD_Window()), old := A_CoordModeMouse, delay := A_MouseDelay, k := HUD_UI(), right := Round(43 * k), y := k = 1 ? y : Round(y * k)
    CoordMode, Mouse, Screen
    SetMouseDelay, -1
    MouseMove, % c.x + c.w - right - 3, % c.y + y, 0 ; two moves, the game does not see a single one
    Sleep, 15
    MouseMove, % c.x + c.w - right, % c.y + y, 0
    SetMouseDelay, %delay%
    CoordMode, Mouse, %old%
}

HUD_SameLines(a, b) {
    diff := 0, all := 0
    for i, n in a
        diff += Abs(n - b[i]), all += Max(n, b[i])
    return (all = 0 or diff / all < 0.25)
}
