; ============================================================
; macro/inventory/gear/weights.ahk
; Sees the limb weights: two grey-blue bands on the legs.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Are they on?
; ------------------------------------------------------------

; Are the limb weights on already? Looks for the two bands on the legs, 3 times, so something passing by
; does not count. false also means "can not see it": then they are used and INV_WearSlot checks it.
INV_WeightsOn() {
    good := 0

    Loop, 5
    {
        s := HUD_Grab()
        if (s) {
            good += INV_LegBands(s)
            HUD_Free(s)
        }

        if (good >= 3)
            return true
        if (A_Index - good >= 3)
            return false

        Sleep, 120
    }

    return false
}

INV_LegsNow() {
    s := HUD_Grab()
    if (!s)
        return false
    n := INV_LegBands(s), HUD_Free(s)
    return n ? true : false
}

; The normal look first, then one for a camera high above him: the bands are flat there and higher up
INV_LegBands(s) {
    xa := Round(s.w / 2 - s.h * 0.12), xb := Round(s.w / 2 + s.h * 0.12), yb := Min(Round(s.h * 0.92), s.h - 80 * HUD_UI())
    return INV_BandPair(s, xa, Round(s.h * 0.6), xb, yb, s.h) or INV_BandPair(s, xa, Round(s.h * 0.57), xb, yb, s.h, true) or INV_DarkPair(s, xa, Round(s.h * 0.5), xb, yb) or INV_DarkPair(s, xa, Round(s.h * 0.5), xb, yb, true)
}

INV_IsOn(name) {
    return name = "Light Vest" ? INV_VestOn() : INV_WeightsOn()
}

; ------------------------------------------------------------
; The bands
; ------------------------------------------------------------

; Two bands next to each other, about the same size. The color alone is not enough: shiny trousers,
; a curb or a wall can have it too.
INV_BandPair(s, xa, ya, xb, yb, size, flat := false) {
    on := {}, list := [], y := ya, thin := false

    while (y < yb) {
        x := xa, run := 0

        while (x < xb + 2) {
            if (x < xb and INV_BandColor(HUD_Px(s, x, y))) {
                on[y * 10000 + x] := 1, run++
            } else {
                if (flat and run * 2 < size * 0.015)  ; a thin edge can join the band to the one on the wrist
                    Loop, % run
                        on.Delete(y * 10000 + x - A_Index * 2)
                run := 0
            }

            x += 2
        }

        y += 2
    }

    if (on.Count() > (flat ? 60000 : 8000))  ; a whole wall or floor. Flat: a grey wall next to him is normal there
        return false

    while (on.Count()) {  ; one piece after the other
        for k in on
            break

        todo := [k], on.Delete(k), n := 0, x1 := 99999, y1 := 99999, x2 := 0, y2 := 0

        while (todo.Length()) {
            k := todo.Pop(), y := k // 10000, x := Mod(k, 10000), n++
            x1 := Min(x1, x), x2 := Max(x2, x), y1 := Min(y1, y), y2 := Max(y2, y)
            for _, d in [2, -2, 20000, -20000]
                if (on.HasKey(k + d))
                    on.Delete(k + d), todo.Push(k + d)
        }

        w := x2 - x1 + 2, h := y2 - y1 + 2
        if (x1 <= xa + 1 or x2 >= xb - 3 or y1 <= ya + 1 or y2 >= yb - 3)  ; goes on outside, so it is something bigger
            continue
        if (w < size * 0.03 or w > size * 0.075 or h < size * (flat ? 0.0052 : 0.017) or h > size * (flat ? 0.03 : 0.055) or w < h * (flat ? 1.6 : 1.1) or n * 4 < w * h * (flat ? 0.55 : 0.28))
            continue

        for _, b in list
            if (Min(w, b.w) > Max(w, b.w) * 0.7 and Abs(y1 - b.y) < size * 0.04 and Abs(x1 - b.x) > size * 0.035 and Abs(x1 - b.x) < size * 0.12) {
                if (!flat or Min(h, b.h) >= size * 0.008)
                    return true

                thin := true
            }
        list.Push({w: w, h: h, x: x1, y: y1})
    }

    return thin and list.Length() >= 4  ; so thin that other things look like it too: the wrists have to be there as well
}

INV_BandColor(c) {  ; night about 36,38,57, day about 16,21,33. Black clothes and the navy mats have r near 0
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return (r >= 7 and b >= 26 and b <= 200 and b - r >= 12 and b >= r * 1.3 and b <= r * 3.6 and g >= r * 0.9 and g <= r * 1.75 and g < b)
}

; In the dark the bands have the color of the street (0,1,23 and 0,2,19), so this looks at the shape:
; black leg, a dark blue strip as high as a band, then the black shoe. On both legs at the same height.
; Without the weights the leg is black down to the floor, and the floor does not turn black again.
; day = in daylight: the same shape, but the strip is grey (75,70,77 and 43,47,65) and has folds.
INV_DarkPair(s, xa, ya, xb, yb, day := false) {
    black := day ? 32 : 10, miss := 0
    st := Max(2, Round(s.h / 540)), edge := Max(2, Round(s.h / 360)), list := [], cur := "", x := xa

    while (x <= xb + st) {
        hit := "", dark := 0, gap := 0, y := ya

        while (x <= xb and y < yb) {
            p := HUD_Px(s, x, y), r := p >> 16, g := p >> 8 & 255, b := p & 255
            if (b <= black and g <= black and r <= black) {
                dark++, gap := 0, y++
                continue
            }

            if (dark >= s.h * 0.03 and (day ? INV_DayBand(r, g, b) : INV_DarkBand(r, g, b))) {
                y1 := y, rr := r, gg := g, bb := b

                while (y < yb) {
                    p := HUD_Px(s, x, y), r := p >> 16, g := p >> 8 & 255, b := p & 255

                    if (day) {
                        if (!INV_DayBand(r, g, b))
                            break

                        y++
                        continue
                    }

                    if (y - y1 < edge)  ; blurred edge
                        rr := r, gg := g, bb := b
                    if (!INV_DarkBand(r, g, b) or Abs(b - bb) > 7 or Abs(g - gg) > 5 or Abs(r - rr) > 5)
                        break

                    rr += (r - rr) / 4, gg += (g - gg) / 4, bb += (b - bb) / 4, y++
                }

                if (y - y1 >= s.h * 0.013 and y - y1 <= s.h * 0.055 and y < yb) {
                    p := HUD_Px(s, x, y + edge)
                    hit := {y: y1, shoe: (p >> 16) <= black and (p >> 8 & 255) <= black and (p & 255) <= black}
                    break
                }

                dark := 0
                continue
            }

            if (++gap > edge)  ; one or two pixels between black and blue are a mix of both
                dark := 0
            y++
        }

        if (day and cur and !hit and miss < 2) {  ; a fold can spoil a column or two
            miss++, x += st
            continue
        }

        miss := 0

        if (cur and (!hit or Abs(hit.y - cur.y) > s.h * 0.004 + st)) {
            if (cur.n * st >= s.h * 0.019 and cur.n * st <= s.h * 0.075 and cur.hi - cur.lo <= s.h * 0.02)
                list.Push(cur)
            cur := ""
        }

        if (hit and !cur)
            cur := {n: 0, x: x, lo: hit.y, hi: hit.y, shoes: 0}
        if (hit)
            cur.n++, cur.y := hit.y, cur.lo := Min(cur.lo, hit.y), cur.hi := Max(cur.hi, hit.y), cur.shoes += hit.shoe
        x += st
    }

    for i, a in list
        for j, b in list
            if (j > i and Min(a.n, b.n) >= Max(a.n, b.n) * 0.55 and Abs(a.lo - b.lo) < s.h * 0.035
                and b.x - a.x > s.h * 0.035 and b.x - a.x < s.h * 0.12 and Max(a.shoes / a.n, b.shoes / b.n) >= 0.6
                and (Min(a.n, b.n) * st >= s.h * 0.03 or Min(a.shoes / a.n, b.shoes / b.n) >= 0.8))  ; narrow ones need the shoe on both legs
                return true

    return false
}

INV_DayBand(r, g, b) {
    return b > 32 and b <= 170 and b >= r - 5 and b >= g - 5 and b - Min(r, g) <= 45
}

INV_DarkBand(r, g, b) {
    return b >= 14 and b <= 55 and b >= r + 8 and b >= g + 8
}

; ------------------------------------------------------------
; Counting
; ------------------------------------------------------------

; One look at the bands: how many pixels in their color, and is the shape on both legs
INV_BandsNow() {
    s := HUD_Grab()
    if (!s)
        return 0
    n := INV_Bands(s), HUD_Free(s)
    return n
}

; Grey-blue pixels around the legs (every second pixel). The character is in the middle
; when shift lock is off. The wrists are left out, wings can cover them.
INV_Bands(s) {
    return INV_BandPixels(s).Length()
}

INV_BandPixels(s) {
    pts := [], xa := Round(s.w / 2 - s.h * 0.1), xb := Round(s.w / 2 + s.h * 0.1)
    y := Round(s.h * 0.67), yb := Min(Round(s.h * 0.92), s.h - 80 * HUD_UI())

    while (y < yb) {
        x := xa

        while (x < xb) {
            if (INV_BandColor(HUD_Px(s, x, y)))
                pts.Push([x, y])
            x += 2
        }

        y += 2
    }

    return pts
}
