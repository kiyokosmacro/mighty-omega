; ============================================================
; macro/game/hud/bars.ahk
; HP, stamina and hunger: colored pixels against the empty color #444444.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Colors
; ------------------------------------------------------------

HUD_IsGrey(c) {  ; the empty part of every bar: #444444, the stamina also #5A5A5A (27 Dec 2026, in a fight)
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return (r >= 61 and r <= 97 and Abs(g - r) <= 7 and Abs(b - r) <= 7)
}

HUD_IsBlue(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return (b >= 180 and b - r >= 100 and b - g >= 25)
}

; The stamina bar. In a fight the game sometimes fades it from blue to red (29 Dec 2026): it still starts light blue (94,185,233)
; and ends in red (255,92,92). part = how far this color is from the start
HUD_IsStamina(c) {
    if (HUD_IsBlue(c))
        return true

    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    if (g < 85 or g > 195 or r < 80 or b < 85)
        return false
    part := (185 - g) / 93
    return (r <= 104 + 166 * part and Abs(b - 233 + 23 * part + 0.73 * (r - 94)) <= 14)
}

HUD_IsColored(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return (Max(r, g, b) >= 110 and Max(r, g, b) - Min(r, g, b) >= 60)
}

HUD_IsLit(c) {
    return (HUD_IsGrey(c) or HUD_IsColored(c) or HUD_IsPaint(c) or HUD_IsStamina(c))
}

; ------------------------------------------------------------
; Reading
; ------------------------------------------------------------

; Can it read the bars? Looks for 2 seconds. Another window in front says nothing about the game, so that counts as yes
HUD_CanSee() {
    Loop, 9
    {
        now := HUD_Read()
        if (now.stam != "" or now.hp != "")
            return true
        Sleep, 250
    }
    return !HUD_Front()
}

; Returns {stam, hp, hunger} as 0-100. A value that cannot be read is "".
HUD_Read() {
    s := HUD_Grab(0.6, 0.4)
    if (!s)
        return {stam: "", hp: "", hunger: ""}
    r := HUD_Parse(s)
    HUD_Free(s)
    return r
}

HUD_Parse(s) {
    static bar := "", key := ""

    res := {stam: "", hp: "", hunger: "", len: "", down: false}
    k := s.cw "x" s.ch

    ; reuse the last position, so the bar is still found when stamina is at 0
    if (key != k or !HUD_BarStillThere(s, bar)) {
        found := HUD_StaminaBar(s)
        if (!found)
            return res

        bar := found, key := k
    }

    len := bar.x2 - bar.x1, h := bar.yb - bar.yt
    res.len := len
    res.stam := HUD_BarFlashes(s, bar) ? 0 : HUD_BarPct(s, bar.x1, bar.y)
    x := bar.x1 + Round(len * 0.05)
    y := HUD_NextBar(s, x, bar.yt, -1, h * 3)

    if (y != "")
    {
        ; knocked: the bar turns red and empties like a timer, that is no HP
        res.down := HUD_IsKnockRed(HUD_Px(s, bar.x1 + Round(len * 0.03), y)) and HUD_IsKnockRed(HUD_Px(s, bar.x1 + Round(len * 0.05), y))
        ; the timer is nearly empty: only the start of the bar is still red. The last bit was read as 4 % HP
        Loop, % Ceil(len * 0.025)
            res.down := res.down or HUD_IsKnockEnd(HUD_Px(s, bar.x1 + A_Index, y))
        res.hp := res.down ? 0 : HUD_BarPct(s, HUD_BarStart(s, bar, x, y), y)
    }

    y := HUD_NextBar(s, x, bar.yb, 1, h * 3)
    if (y != "")
        res.hunger := HUD_BarPct(s, HUD_BarStart(s, bar, x, y), y)
    return res
}

; ------------------------------------------------------------
; Finding the bars
; ------------------------------------------------------------

HUD_BarStillThere(s, bar) {
    if (!IsObject(bar))
        return false

    past := bar.x2 + HUD_BarGap(s)  ; it goes on behind its end: only a part of it was found, so look again
    if (HUD_IsBarPx(s, past + 2, bar.y) and HUD_IsBarPx(s, past + 6, bar.y))
        return false

    if (!HUD_BarWhole(s, bar))
        return false

    if (HUD_BarFlashes(s, bar))
        return true

    hit := 0, n := 0, x := bar.x1 + 2
    while (x < bar.x2 - 2) {
        c := HUD_Px(s, x, bar.y), n++
        if (HUD_IsGrey(c) or HUD_IsStamina(c))
            hit++
        x += 4
    }
    return (n > 0 and hit / n >= 0.9)
}

; Is it the whole bar? Something can be over the bars when it is found, a chat or the overlay of Discord: then it began too late
; or a piece of that was part of it, and hunger, stamina and body fatigue could not be read anymore after it was gone (31 Dec 2026).
; Is the same bar found again and again, it counts for the rest of 2 seconds, or it would look for it in every picture
HUD_BarWhole(s, bar) {
    static asked := "", at := 0, n := 0

    left := 0, first := 0, last := 0, near := 0, mid := (bar.x1 + bar.x2) // 2, gap := HUD_BarGap(s)
    for _, d in [2, 6, 10, 14]  ; there is a dark line between the full and the empty part, so not only one place
        left += HUD_IsBarPx(s, bar.x1 - gap - d, bar.y) ? 1 : 0
    for _, d in [1, 4, 7, 10]
        first += HUD_IsBarPx(s, bar.x1 + d, bar.y) ? 1 : 0, last += HUD_IsBarPx(s, bar.x2 - d, bar.y) ? 1 : 0
    Loop, % gap + 1  ; HUD_BarPct gives up when the bar does not start right there
        near += HUD_IsBarPx(s, bar.x1 + A_Index - 1, bar.y) ? 1 : 0
    high := HUD_IsBarPx(s, mid, bar.yt - 2) and HUD_IsBarPx(s, mid, bar.yt - 3) or HUD_IsBarPx(s, mid, bar.yb + 2) and HUD_IsBarPx(s, mid, bar.yb + 3)
    if (left < 2 and near and first > 1 and last > 1 and !high)
        return true

    me := bar.x1 " " bar.x2 " " bar.y
    if (me != asked or A_TickCount - at >= 2000)
        asked := me, at := A_TickCount, n := 0
    return ++n > 4  ; four, because bars, combat tag, purple bar and body fatigue each remember it
}
; No stamina left: the whole empty bar flashes between grey and red (90,90,90 to 255,71,74), everywhere the same color (29 Dec 2026)
HUD_BarFlashes(s, bar) {
    if (!IsObject(bar))
        return false

    low := 255, high := 0
    Loop, 9
    {
        c := HUD_Px(s, Round(bar.x1 + (bar.x2 - bar.x1) * A_Index / 10), bar.y), r := c >> 16, g := (c >> 8) & 255, b := c & 255
        if (r < 98 or g < 60 or g > 95 or b < 60 or b > 98 or Abs(g - b) > 14 or r - g < 12)
            return false
        low := Min(low, r), high := Max(high, r)
    }
    return (high - low <= 40)
}

; The stamina bar never gets shorter. Looks it shorter than before at the same place, the empty part has a color nobody knows:
; then the old length counts, or the combat tag is looked for at the wrong place and the fight seems to be over
HUD_StaminaBar(s) {
    static best := "", key := ""
    k := s.cw "x" s.ch, found := HUD_FindStamina(s)
    if (key != k)
        best := "", key := k
    if (!found)
        return HUD_BarFlashes(s, best) ? best : ""

    if (IsObject(best) and Abs(found.x1 - best.x1) <= 6 and Abs(found.y - best.y) <= 4 and found.x2 < best.x2)
        return best
    return best := found
}

HUD_FindStamina(s) {
    gap := HUD_BarGap(s), minLen := HUD_FitW(s) * 0.12, maxX := Floor(minLen), y := 2

    while (y < s.h) {
        x := 0

        while (x < maxX) {
            c := NumGet(s.p + 0, (y * s.w + x) * 4, "UInt") & 0xFFFFFF
            if ((c & 255) < 180 or !HUD_IsBlue(c)) {
                x += 2
                continue
            }

            x1 := x, x2 := x, miss := 0

            while (x2 < s.w and miss <= gap) {  ; allow the blended pixel between blue and grey
                c := HUD_Px(s, x2, y)
                miss := (HUD_IsStamina(c) or HUD_IsGrey(c)) ? 0 : miss + 1
                x2++
            }

            x2 -= miss

            if (x2 - x1 >= minLen and HUD_DarkLeft(s, x1, y)) {
                xm := (x1 + x2) // 2, yt := y, yb := y
                while (yt > 0 and HUD_IsBarPx(s, xm, yt - 1))
                    yt--
                while (yb < s.h - 1 and HUD_IsBarPx(s, xm, yb + 1))
                    yb++

                if (yb - yt >= 3 and yb - yt < (x2 - x1) * 0.15) {
                    ; the ends are ragged, so measure the length again on the middle row
                    ym := (yt + yb) // 2, x1 := xm, x2 := xm
                    x1 := HUD_BarEnd(s, xm, ym, -1), x2 := HUD_BarEnd(s, xm, ym, 1)
                    return {x1: x1, x2: x2, yt: yt, yb: yb, y: ym}
                }
            }

            x := x2 + 1
        }

        y += 2
    }

    return ""
}

; Walks to the end of a bar. Between the full and the empty part is a thin dark line, wider in
; a bigger window, that is not the end.
HUD_BarStart(s, bar, x, y) {  ; where the HP or hunger bar really begins, x is a bit inside it
    return Max(HUD_BarEnd(s, x, y, -1), bar.x1 - Round((bar.x2 - bar.x1) * 0.02))
}

HUD_BarEnd(s, x, y, dir) {
    gap := HUD_BarGap(s)

    Loop {
        found := 0

        Loop, % gap + 1
            if (HUD_IsLit(HUD_Px(s, x + dir * A_Index, y))) {
                found := A_Index
                break
            }
        if (!found)
            return x

        x += dir * found
    }
}

HUD_BarGap(s) {
    return Max(2, Ceil(HUD_FitW(s) / 480))
}

HUD_IsBarPx(s, x, y) {
    c := HUD_Px(s, x, y)
    return (HUD_IsStamina(c) or HUD_IsGrey(c))
}

HUD_DarkLeft(s, x, y) {  ; the bars have a black brush outline, the sky does not
    Loop, % Max(4, Round(HUD_FitW(s) * 0.02))
    {
        if (x - A_Index < 0)
            return false
        c := HUD_Px(s, x - A_Index, y)
        if (Max(c >> 16, (c >> 8) & 255, c & 255) < 40)
            return true
    }
    return false
}

; From the stamina bar, walk up (-1) or down (1) to the middle of the next bar.
HUD_NextBar(s, x, y, dir, limit) {
    y += dir * 2, n := 0
    while (HUD_IsLit(HUD_Px(s, x, y)) and n++ < limit)
        y += dir

    while (!HUD_IsLit(HUD_Px(s, x, y))) {
        y += dir
        if (n++ > limit)
            return ""
    }

    start := y
    while (HUD_IsLit(HUD_Px(s, x, y)) and n++ < limit * 2)
        y += dir
    if (Abs(y - start) < 3)
        return ""

    return (start + y) // 2
}

HUD_BarPct(s, x, y) {
    full := 0, empty := 0, miss := 0, gap := HUD_BarGap(s)

    while (x < s.w and miss <= gap) {
        c := HUD_Px(s, x, y)
        if (HUD_IsGrey(c) or HUD_IsPaint(c))
            empty++, miss := 0
        else if (HUD_IsColored(c) or HUD_IsStamina(c))
            full++, miss := 0
        else
            miss++
        x++
    }

    if (full + empty < HUD_FitW(s) * 0.05)
        return ""

    return Round(100 * full / (full + empty), 1)
}
