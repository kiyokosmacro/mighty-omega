; ============================================================
; macro/inventory/gear/vest.ahk
; Sees the light vest: bright green on the body.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Is it on?
; ------------------------------------------------------------

; Is the light vest on already? Looks for the green on the body, 3 times.
; false also means "can not see it" (long hair, wings or a cape over it).
INV_VestOn() {
    good := 0

    Loop, 5
    {
        s := HUD_Grab()
        if (s) {
            good += INV_VestIn(s)
            HUD_Free(s)
        }

        if (good >= 3)
            return true
        if (A_Index - good >= 3)
            return false

        Sleep, 100
    }

    return false
}

; The vest: one green piece in the middle of the screen. Its green has nearly no blue in it (52,96,0).
; The darker the light the less red is left: 25,64,6 then 7,38,2 then 1,28,0 then 0,13,0. In daylight 50,90,16. Plants have more blue (0,22,6), the pads are bright without red.
; The Leave button and the price can cover a part of it in the treadmill menu.
INV_VestIn(s) {
    st := Max(1, Round(s.h / 360)), xa := Round(s.w / 2 - s.h * 0.16), xb := Round(s.w / 2 + s.h * 0.16)
    on := {}, y := Round(s.h * 0.25), yb := Round(s.h * 0.8), dim := INV_Dimmest(s)

    while (y < yb) {
        x := xa

        while (x < xb) {
            p := HUD_Px(s, x, y), r := p >> 16 & 255, g := p >> 8 & 255, b := p & 255
            if (g >= Max(9, dim) and r <= g * 0.7 and r >= (g - 36) * 0.5 and b <= g * (g < 50 ? 0.08 : 0.27))  ; the same rule is below
                on[y * 10000 + x] := 1
            x += st
        }

        y += st
    }

    while (on.Count()) {
        for k in on
            break

        todo := [k], on.Delete(k), n := 0, x1 := 99999, y1 := 99999, x2 := 0, y2 := 0

        while (todo.Length()) {
            k := todo.Pop(), y := k // 10000, x := Mod(k, 10000), n++
            x1 := Min(x1, x), x2 := Max(x2, x), y1 := Min(y1, y), y2 := Max(y2, y)
            for _, d in [st, -st, st * 10000, -st * 10000]
                if (on.HasKey(k + d))
                    on.Delete(k + d), todo.Push(k + d)
        }

        w := x2 - x1 + st, h := y2 - y1 + st
        if (w >= s.h * 0.018 and h >= s.h * 0.018 and w <= s.h * 0.25 and h <= s.h * 0.3 and n * st * st >= w * h * 0.5
            and Abs((x1 + x2) / 2 - s.w / 2) < s.h * 0.07)
            return true
    }

    ; from the side an arm covers it and only a thin edge is left, so count every pixel in that green.
    ; Pictures without the vest have none at all, the thin edge has 80 x this unit
    need := s.h * s.h / 100000 * 20, n := 0, y := Round(s.h * 0.38), yb := Round(s.h * 0.72), xb := Round(s.w / 2 + s.h * 0.1)

    while (y < yb) {
        x := Round(s.w / 2 - s.h * 0.1)

        while (x < xb) {
            p := HUD_Px(s, x, y), g := p >> 8 & 255

            if (g >= Max(10, dim)) {
                r := p >> 16 & 255, b := p & 255
                if (r <= g * 0.7 and r >= (g - 36) * 0.5 and b <= g * (g < 50 ? 0.08 : 0.27))
                    if (++n >= need)
                        return true
            }

            x++
        }

        y++
    }

    return false
}

; The darkest green that can still be the vest here. In a bright room the vest is bright too, and
; nearly black green is only a dark strand of hair (8,16,0 in red hair, counted as the vest before).
INV_Dimmest(s) {
    st := Max(4, Round(s.h / 120)), sum := 0, n := 0, y := Round(s.h * 0.38), yb := Round(s.h * 0.72), xb := Round(s.w / 2 + s.h * 0.1)
    while (y < yb) {
        x := Round(s.w / 2 - s.h * 0.1)
        while (x < xb)
            p := HUD_Px(s, x, y), sum += Max(p >> 16 & 255, p >> 8 & 255, p & 255), n++, x += st
        y += st
    }
    return n ? sum / n * 0.22 : 0
}

; ------------------------------------------------------------
; Before and after a click
; ------------------------------------------------------------

; How much of the character is green in any way, for comparing before and after a click. "" = can not see
INV_Green() {
    s := HUD_Grab()
    if (!s)
        return ""
    n := INV_GreenIn(s), HUD_Free(s)
    return n
}

INV_GreenIn(s) {
    st := Max(1, Round(s.h / 360)), n := 0, y := Round(s.h * 0.4), yb := Round(s.h * 0.75), xb := Round(s.w / 2 + s.h * 0.08), dim := INV_Dimmest(s)

    while (y < yb) {
        x := Round(s.w / 2 - s.h * 0.08)

        while (x < xb) {
            p := HUD_Px(s, x, y), r := p >> 16 & 255, g := p >> 8 & 255, b := p & 255
            n += g >= Max(8, dim) and g >= r * 1.25 and g >= b * 3 + 3
            x += st
        }

        y += st
    }

    return n
}

; Was there green before, and is most of it gone now?
INV_GreenGone(before) {
    if (before = "" or before < 60)
        return false
    now := INV_Green()
    return now != "" and now <= before * 0.3
}

; Waits until the green is gone, or until it is back. false = that did not happen in time
INV_WaitGreen(before, gone, ms) {
    start := A_TickCount
    Loop {
        if (INV_GreenGone(before) = gone)
            return true
        Sleep, 60
    } Until (A_TickCount - start > ms)
    return false
}
