; ============================================================
; macro/game/hud/combat-tag.ahk
; The red paint behind the name: in combat or knocked.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; In combat? true / false, or "" when the bars can not be seen.
; One picture for a fight: tag (1, 0 or "" = can not tell), down (knocked), hp, stam and purple (the bar of the mode).
; icon = also look for the blue icon that is there while the mode comes on
HUD_Fight(icon := false) {
    s := HUD_Grab(0.6, 0.4)
    if (!s)
        return {tag: "", down: false, hp: "", stam: "", purple: "", popping: ""}
    r := HUD_Parse(s), r.tag := HUD_FindCombat(s), r.purple := HUD_FindPurple(s)
    r.popping := icon ? HUD_FindStatus(s, "Mode", true) >= 0.64 : ""
    HUD_Free(s)
    return r
}

; The purple bar under the hunger, 0-100 or "". It only goes down while the mode is on
HUD_FindPurple(s) {
    bar := HUD_StaminaBar(s)
    if (!bar)
        return ""

    len := bar.x2 - bar.x1, x := bar.x1 + Round(len * 0.04), y := bar.y + Round(len * 0.04)
    while (!HUD_IsPurple(HUD_Px(s, x, y)))
        if (++y > bar.y + len * 0.12)
            return ""
    top := y
    while (HUD_IsPurple(HUD_Px(s, x, y)))
        y++
    y := (top + y) // 2

    ; full = 47.5 % as long as the stamina bar. The empty part does not count, a hard hit paints it red
    full := 0, miss := 0, gap := HUD_BarGap(s)
    while (x < s.w and miss <= gap) {
        if (HUD_IsPurple(HUD_Px(s, x, y)))
            full := x - bar.x1, miss := 0
        else
            miss++
        x++
    }
    return Round(Min(100, 100 * full / (len * 0.475)), 1)
}

HUD_IsPurple(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return (b >= 85 and r >= 50 and g < 60 and b > r and b - g >= 65)
}

HUD_InCombat() {
    s := HUD_Grab(0.6, 0.4)
    if (!s)
        return ""
    r := HUD_FindCombat(s)
    HUD_Free(s)
    return r
}

; In combat there is red paint behind the name, above the HP bar. It stops before the trait.
; A wall can have the same red (29 Dec 2026). Is it also red above the paint or behind the trait, the brush has to be there: it is
; always the same picture, its light and dark spots are in brush (A = 100 red, 3 more per letter)
HUD_FindCombat(s) {
    static bar := "", key := "", brush := "IKKNMONOOTKIIIIIIIJIIIIIKKLSUUMLKPOSMUMKORUUUUUUUPJIIIIIIIIIIIIIIIIIIIJSUUUUUUUUUUUUUUUUUURSUUUUUUUSMTPULQPKKKTUUUUUUUUU"
    k := s.cw "x" s.ch

    if (key != k or !HUD_BarStillThere(s, bar)) {
        bar := HUD_StaminaBar(s), key := k
        if (!bar)
            return ""
    }

    len := bar.x2 - bar.x1, red := 0, n := 0, side := 0, m := 0, wall := 0, like := 0

    for _, up in [0.145, 0.13, 0.115] {
        y := Round(bar.y - len * up)
        Loop, 40
        {
            c := HUD_Px(s, Round(bar.x1 + len * (0.2 + 0.0095 * (A_Index - 1))), y), n++
            if (HUD_IsPaint(c))
                red++, like += Abs((c >> 16) - 100 - 3 * (Asc(SubStr(brush, n, 1)) - 65)) <= 10
        }
        Loop, 6
            side += HUD_IsPaint(HUD_Px(s, Round(bar.x1 + len * (0.645 + 0.004 * (A_Index - 1))), y)), m++
    }

    if (red / n <= 0.45)
        return false

    y := Round(bar.y - len * 0.19)
    Loop, 40
        wall += HUD_IsPaint(HUD_Px(s, Round(bar.x1 + len * (0.2 + 0.0095 * (A_Index - 1))), y))
    return (wall > 3 or side / m >= 0.5) ? like / n > 0.6 : true
}

; The red paint of the combat tag, also used for the missing part of the HP bar in combat.
HUD_IsPaint(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return (r >= 95 and r <= 200 and Abs(g / r - 0.4) < 0.05 and Abs(b / r - 0.4) < 0.05)
}

; Real red. Low HP is orange or green, the lost HP in combat is 160,63,63
HUD_IsKnockRed(c) {
    return ((c >> 16) > 200 and ((c >> 8) & 255) < 80 and (c & 255) < 60)
}

; The same at the start of the bar, where it is darker. Low HP has half as much green as red there, the paint 0.4
HUD_IsKnockEnd(c) {
    r := c >> 16
    return (r >= 130 and ((c >> 8) & 255) < r * 0.2 and (c & 255) < r * 0.2)
}
