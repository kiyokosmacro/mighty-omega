; ============================================================
; macro/game/bag/rhythm.ahk
; The rhythm bar next to the character.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; How full the rhythm bar next to the character is: 0-100, -1 = there is no bar, "" = can
; not tell (no picture, or a window under 700 high, where the lines are too thin).
HUD_Rhythm() {
    static last := ""

    s := HUD_Grab()
    if (!s)
        return ""
    if (s.h < 700)
        level := ""
    else
    {
        bar := last = "" ? "" : HUD_RhythmFill(s, last)
        if (!bar)
            bar := HUD_FindRhythm(s)
        level := bar ? bar.level : -1
        if (bar)
            last := bar.x
    }

    HUD_Free(s)
    return level
}

; The bar is a thin upright frame: two blue lines with dark on both sides, the same colors
; in every light. Inside, purple = charged (from the bottom up) and green = empty.
; Returns {x, rows, level} or "".
HUD_FindRhythm(s) {
    step := Max(2, Round(s.h / 200)), gapMin := Max(4, Floor(s.h * 0.007)), gapMax := Ceil(s.h * 0.022)
    xa := Max(4, Round(s.w / 2 - s.h * 0.32)), xb := Min(s.w - gapMax - 5, Round(s.w / 2 + s.h * 0.32))
    found := {}, full := {}, empty := {}, y := Round(s.h * 0.2), yb := Round(s.h * 0.88), best := 0, at := 0

    while (y < yb) {
        x := xa, line := (y * s.w) * 4

        while (x < xb) {
            b := NumGet(s.p + 0, line + x * 4, "UChar")

            if (b >= 72 and b <= 172 and HUD_IsFrameLine(s, x, y)) {
                gap := gapMin

                while (gap <= gapMax) {
                    if (HUD_IsFrameLine(s, x + gap, y)) {
                        k := x // 3, found[k] := (found[k] ? found[k] : 0) + 1
                        c := HUD_Px(s, x + gap // 2, y), cr := c >> 16, cg := (c >> 8) & 255
                        if (cr > cg + 8)
                            full[k] := (full[k] ? full[k] : 0) + 1
                        else if (cg > cr + 8)
                            empty[k] := (empty[k] ? empty[k] : 0) + 1
                        x += gap
                        break
                    }

                    gap++
                }
            }

            x++
        }

        y += step
    }

    for k, n in found {
        sum := n + (found[k + 1] ? found[k + 1] : 0)
        if (sum > best)
            best := sum, at := k
    }

    if (best < 10)
        return HUD_RhythmFill(s)

    p := (full[at] ? full[at] : 0) + (full[at + 1] ? full[at + 1] : 0)
    q := (empty[at] ? empty[at] : 0) + (empty[at + 1] ? empty[at + 1] : 0)
    return {x: at * 3, rows: best, level: p + q ? Round(100 * p / (p + q)) : 0}
}

; Frame blue, and darker within 3 pixels on both sides.
HUD_IsFrameLine(s, x, y) {
    c := HUD_Px(s, x, y), r := c >> 16, g := (c >> 8) & 255, b := c & 255
    if (b < 72 or b < r * 1.4 or b > r * 1.95 or b < g * 1.25 or b > g * 1.6)
        return false
    left := 255, right := 255
    Loop, 3
        left := Min(left, HUD_Px(s, x - A_Index, y) & 255), right := Min(right, HUD_Px(s, x + A_Index, y) & 255)
    return (left < b * 0.72 and right < b * 0.72)
}

; With the camera far away the frame of the bar is only a blurry line. The inside always has the same
; colors, in any light: 151,108,182 = charged, 87,126,110 = empty. A thin strip of them with something darker on both sides
HUD_RhythmFill(s, near := "") {  ; near = only around this x, that is fast
    step := Max(2, Round(s.h / 360)), wide := Ceil(s.h * 0.02), full := {}, empty := {}, y := Round(s.h * 0.2), yb := Round(s.h * 0.88)
    xa := Max(wide + 5, Round(s.w / 2 - s.h * 0.32)), xb := Min(s.w - wide - 5, Round(s.w / 2 + s.h * 0.32))
    if (near != "")
        xa := Max(xa, near - 40), xb := Min(xb, near + 40)

    while (y < yb) {
        x := xa, line := (y * s.w) * 4

        while (x < xb) {
            c := NumGet(s.p + 0, line + x * 4, "UInt") & 0xFFFFFF, kind := HUD_RhythmColor(c)

            if (kind) {
                l := x, r := x
                while (x - l <= wide and HUD_RhythmColor(HUD_Px(s, l - 1, y)) = kind)
                    l--
                while (r - x <= wide and HUD_RhythmColor(HUD_Px(s, r + 1, y)) = kind)
                    r++
                w := r - l + 1, lb := 255, rb := 255
                Loop, 4
                    lb := Min(lb, HUD_Px(s, l - A_Index, y) & 255), rb := Min(rb, HUD_Px(s, r + A_Index, y) & 255)

                if (w >= 3 and w <= wide and lb < (c & 255) * 0.65 and rb < (c & 255) * 0.65) {
                    k := (l + r) // 12
                    if (kind = 1)
                        full[k] := (full[k] ? full[k] : 0) + 1
                    else
                        empty[k] := (empty[k] ? empty[k] : 0) + 1
                }

                x := r + 1
            }

            x += 2
        }

        y += step
    }

    best := 0, at := 0

    for _, list in [full, empty]
        for k in list {
            sum := 0
            for _, i in [k, k + 1]
                sum += (full[i] ? full[i] : 0) + (empty[i] ? empty[i] : 0)
            if (sum > best)
                best := sum, at := k
        }
    if (best < 14)
        return ""

    p := (full[at] ? full[at] : 0) + (full[at + 1] ? full[at + 1] : 0)
    return {x: at * 6, rows: best, level: Round(100 * p / best)}
}

HUD_RhythmColor(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return Abs(b - 182) < 6 and Abs(r - 151) < 6 and Abs(g - 108) < 6 ? 1 : Abs(b - 110) < 6 and Abs(r - 87) < 6 and Abs(g - 126) < 6 ? 2 : 0
}
