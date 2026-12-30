; ============================================================
; macro/game/screen/movement.ahk
; Did he move? Compares two pictures. Auto uses this too.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

AU_Shot() {
    s := HUD_Grab()
    if (!s)
        return ""
    g := AU_Grid(s)
    HUD_Free(s)
    return g
}

; Brightness at 120 places in the upper part of the picture and at the sides, not on him, the bars or the hotbar
AU_Grid(s) {
    g := []

    Loop, 12
    {
        row := A_Index

        Loop, 20
        {
            x := (A_Index - 0.5) / 20, y := 0.04 + (row - 0.5) * 0.068
            if ((x < 0.45 and y < 0.3) or (x < 0.05) or (x > 0.33 and x < 0.67 and y > 0.3))
                continue

            c := HUD_Px(s, Round(x * s.w), Round(y * s.h)), g.Push(((c >> 16) + 2 * ((c >> 8) & 255) + (c & 255)) / 4)
        }
    }

    return g
}

; How many percent of those places changed
AU_Moved(a, b) {
    n := 0
    for i, v in a
        n += Abs(v - b[i]) > 12
    return Round(100 * n / a.Length())
}

; What it did and when, only with DevMode=1
AU_Log(text) {
    global DevMode
    if (DevMode = 1)
        FileAppend, %A_Hour%:%A_Min%:%A_Sec% %text%`n, %LogDir%\auto.txt
}

; A picture of the game for the log. Gives its path, "off" without DevMode
LogShot() {
    global DevMode
    if (DevMode != 1)
        return "off"
    file := WH_Shot()
    if (file = "")
        return "none"
    SplitPath, file, name
    FileMove, %file%, %LogDir%\Pictures\%name%, 1
    return LogDir "\Pictures\" name
}
