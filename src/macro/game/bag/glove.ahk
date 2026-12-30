; ============================================================
; macro/game/bag/glove.ahk
; The red glove on the bag, for Strike Speed.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; The red glove that shows on the bag when it is time to punch: {x, y, size} or "" when it is not
; there. near = where it was last time, that spot is looked at first because it is much faster.
HUD_Glove(near := "", only := false) {  ; only = true: just around the last one, that is much faster
    s := HUD_Grab(0.9, 0.88)
    if (!s)
        return ""
    if (only and IsObject(near))
        d := Max(near.size * 2, s.ch * 0.09), g := HUD_GloveIn(s, near.x - d, near.y - d, near.x + d, near.y + d, Max(2, Round(near.size / 20)))
    else
        g := HUD_FindGlove(s, near)
    HUD_Free(s)
    return g
}

HUD_FindGlove(s, near := "") {
    if (IsObject(near)) {
        d := near.size * 1.3
        g := HUD_GloveIn(s, near.x - d, near.y - d, near.x + d, near.y + d, Max(2, Round(near.size / 20)))
        if (g)
            return g
    }
    return HUD_GloveIn(s, s.cw * 0.12, s.ch * 0.1, s.cw * 0.88, s.ch * 0.88, Max(3, Round(HUD_FitW(s) / 320)))
}

; Two shades of red (220,72,56 and 186,60,48) in one round blob, with the dark grey cuff (54,66,72) below it.
HUD_GloveIn(s, xa, ya, xb, yb, step) {
    xa := Max(0, Round(xa)), ya := Max(0, Round(ya)), xb := Min(s.w - 1, Round(xb)), yb := Min(s.h - 1, Round(yb))
    red := {}, cuff := [], p := s.p, w := s.w, y := ya, row := 0

    while (y <= yb) {
        x := xa, col := 0, at := p + (y * w + xa) * 4, jump := step * 4

        while (x <= xb) {
            c := NumGet(at + 0, "UInt") & 0xFFFFFF, r := c >> 16

            if (r >= 172 and r <= 236) {
                g := (c >> 8) & 255, b := c & 255
                if (Abs(g - r * 0.325) <= 9 and Abs(b - r * 0.255) <= 9)
                    red[row * 10000 + col] := r > 202 ? 1 : 2
            } else if (r >= 45 and r <= 64) {
                g := (c >> 8) & 255, b := c & 255
                if (Abs(g - r - 11) <= 5 and Abs(b - r - 18) <= 6)
                    cuff.Push([x, y])
            }

            x += step, col++, at += jump
        }

        y += step, row++
    }

    best := "", most := 0

    for start, kind in red {
        if (!kind)
            continue

        todo := [start], red[start] := 0, n := 0, light := kind = 1 ? 1 : 0, sx := 0, sy := 0, x1 := 99999, x2 := -1, y1 := 99999, y2 := -1

        while (todo.Length()) {
            k := todo.Pop(), n++, r := k // 10000, c := Mod(k, 10000), sx += c, sy += r
            x1 := Min(x1, c), x2 := Max(x2, c), y1 := Min(y1, r), y2 := Max(y2, r)
            for _, o in [-10001, -10000, -9999, -1, 1, 9999, 10000, 10001]
                if (red[k + o])
                    light += red[k + o] = 1, red[k + o] := 0, todo.Push(k + o)
        }

        bw := x2 - x1 + 1, bh := y2 - y1 + 1
        if (n < 12 or n <= most or bw / bh > 1.8 or bh / bw > 1.8 or n / (bw * bh) < 0.38 or light / n < 0.2 or light / n > 0.92)
            continue

        dark := 0, left := xa + (x1 - bw * 0.4) * step, right := xa + (x2 + bw * 0.4) * step, top := ya + (y1 + bh * 0.3) * step, low := ya + (y2 + bh * 0.6) * step
        for _, q in cuff
            if (q[1] >= left and q[1] <= right and q[2] >= top and q[2] <= low)
                dark++
        if (dark < Max(2, n * 0.06))
            continue

        most := n, best := {x: Round(xa + sx / n * step), y: Round(ya + sy / n * step), size: Max(bw, bh) * step}
    }

    return best
}
