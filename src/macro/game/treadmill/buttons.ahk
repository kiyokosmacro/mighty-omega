; ============================================================
; macro/game/treadmill/buttons.ahk
; The buttons for stats and levels, and the hands.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Buttons and levels
; ------------------------------------------------------------

; Flat buttons of one color between 25% and 75% of the width, from top to bottom
TM_Buttons(s, r, g, b, space := 0.012) {
    list := [], open := [], fw := HUD_FitW(s), fh := HUD_FitH(s), stepY := Max(2, Round(fh * 0.0035)), stepX := Max(2, Round(fw * 0.003))
    xa := Round(s.w / 2 - fw * 0.25), xb := Round(s.w / 2 + fw * 0.25), y := Round(s.h / 2 - fh * 0.35), yb := s.h / 2 + fh * 0.45, gap := fw * space, p := s.p, w := s.w

    while (y < yb) {
        x := xa, from := -1, last := -1

        while (x <= xb + gap + stepX) {
            hit := false
            if (x < xb) {
                c := NumGet(p + 0, (y * w + x) * 4, "UInt")
                hit := Abs((c >> 16 & 255) - r) < 9 and Abs((c >> 8 & 255) - g) < 9 and Abs((c & 255) - b) < 9
            }

            if (hit) {
                if (from < 0)
                    from := x, n := 0
                last := x, n++
            } else if (from >= 0 and x - last > gap) {  ; the end of a run, letters in it are allowed
                if (last - from > fw * 0.05 and n * stepX > (last - from) * 0.3) {
                    found := false
                    for _, q in list
                        if (y - q.y2 < fh * 0.028 and Abs(q.x1 - from) < fw * 0.015 and Abs(q.x2 - last) < fw * 0.015)
                            q.y2 := y, found := true
                    if (!found)
                        list.Push({x1: from, x2: last, y1: y, y2: y})
                }

                from := -1
            }

            x += stepX
        }

        y += stepY
    }

    out := []
    for _, q in list
        if (q.y2 - q.y1 >= fh * 0.01 and q.y2 - q.y1 < fh * 0.08)
            out.Push({x: Round((q.x1 + q.x2) / 2), y: Round((q.y1 + q.y2) / 2), w: q.x2 - q.x1, h: q.y2 - q.y1})
    return out
}

; All the level buttons, from the top. One can be hidden for a while (a popup, the mouse on it): then its place
; is known from the last time all of them were there, or from the gap between the others. "" = can not tell which
; ones are missing. Never guess: with 4 of 5 the last one is not always level 4
TM_Levels(v, count) {
    static full := "", size := ""

    seen := v.levels, now := v.w "x" v.h
    if (seen.Length() = count) {
        full := seen, size := now
        return seen
    }

    if (seen.Length() > count or seen.Length() < 2)
        return ""

    if (full.Length() = count and size = now) {
        list := [], used := 0, near := (full[count].y - full[1].y) / (count - 1) / 3

        for i, spot in full {
            hit := spot
            for _, b in seen
                if (Abs(b.y - spot.y) < near)
                    hit := b, used++
            list.Push(hit)
        }

        return used = seen.Length() ? list : ""
    }

    step := seen[2].y - seen[1].y, list := []
    for i, b in seen
        if (i > 1)
            step := Min(step, b.y - seen[i - 1].y)

    for i, b in seen {
        if (i > 1)
            Loop, % Round((b.y - seen[i - 1].y) / step) - 1
                list.Push({x: b.x, y: Round(seen[i - 1].y + step * A_Index), w: b.w, h: b.h, ok: true})
        list.Push(b)
    }

    return list.Length() = count ? list : ""
}

; A level that is too high has a red number, a good one is white
TM_RedNumber(s, b) {
    red := 0, white := 0, y := Round(b.y - b.h / 2)

    while (y <= b.y + b.h / 2) {
        x := Round(b.x - HUD_FitW(s) * 0.012)

        while (x <= b.x + HUD_FitW(s) * 0.012) {
            c := HUD_Px(s, x, y), r := c >> 16, g := c >> 8 & 255
            if (r > 170 and g < 130)
                red++
            else if (r > 170 and g > 170)
                white++
            x++
        }

        y++
    }

    return red > white
}

; ------------------------------------------------------------
; Hands
; ------------------------------------------------------------

TM_GreenHand(s) {
    n := 0, sx := 0, sy := 0, fw := HUD_FitW(s), fh := HUD_FitH(s), d := Max(2, Round(fh * 0.004)), y := Round(s.h / 2 - fh * 0.15)

    while (y < s.h / 2 + fh * 0.2) {
        x := Round(s.w / 2 - fw * 0.1)

        while (x < s.w / 2 + fw * 0.1) {
            c := NumGet(s.p + 0, (y * s.w + x) * 4, "UInt")
            if (Abs((c >> 16 & 255) - 121) < 14 and (c >> 8 & 255) > 240 and Abs((c & 255) - 152) < 14)
                n++, sx += x, sy += y
            x += d
        }

        y += d
    }

    if (n * d * d < fh * fh * 0.0012)
        return ""

    return {x: Round(sx / n), y: Round(sy / n)}
}

; White hand of a free treadmill, the one closest to the middle. {x, y} or ""
TM_WhiteHand(s, bench := false) {  ; bench = true: looks further to the sides and lower
    best := "", fw := HUD_FitW(s), fh := HUD_FitH(s), sx := bench ? 0.45 : 0.35, low := bench ? 0.45 : 0.35
    for _, t in TM_Shapes(s, s.w / 2 - fw * sx, s.h / 2 - fh * 0.3, s.w / 2 + fw * sx, s.h / 2 + fh * low, fh * 0.025, fh * 0.12, 245) {
        if (TM_Like(t, "hand") < 0.75)
            continue
        t.far := Abs(t.x - s.w / 2) + Abs(t.y - s.h / 2) / 2
        if (!best or t.far < best.far)
            best := t
    }
    return best
}
