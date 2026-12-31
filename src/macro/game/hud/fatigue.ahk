; ============================================================
; macro/game/hud/fatigue.ahk
; Reads the number behind "Body Fatigue:".
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Finding it
; ------------------------------------------------------------

; The number behind "Body Fatigue:", for example 18.38, or "" when it can not be read.
HUD_Fatigue() {
    s := HUD_Grab(0.6, 0.4)
    if (!s)
        return ""
    r := HUD_FindFatigue(s)
    HUD_Free(s)
    return r
}

; The text is to the right of the HP bar, which is right above the stamina bar.
HUD_FindFatigue(s) {
    static bar := "", key := ""
    k := s.cw "x" s.ch
    if (key != k or !HUD_BarStillThere(s, bar)) {  ; looking for the bar is slow, so remember it
        bar := HUD_FindStamina(s), key := k
        if (!bar)
            return ""
    }
    len := bar.x2 - bar.x1
    return HUD_ReadFatigue(s, Round(bar.x2 + len * 0.02), Round(bar.y - len * 0.1), Round(bar.x2 + len * 0.48), Round(bar.y - len * 0.02))
}

; ------------------------------------------------------------
; Reading the number
; ------------------------------------------------------------

; How much a pixel is text: 1 = the pink of the letters, 0 = outline or background.
HUD_TextInk(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    if (r < 25 or Abs(g / r - 0.8) > 0.07 or Abs(b / r - 0.72) > 0.08)
        return 0
    return Min(1, r / 225)
}

; Reads the text in a box. The game writes it in Permanent Marker, so the place of every
; character follows from the size of the letters. The digits are pictures from that font:
; [character, width in 1/1000 of the font size, picture width, 16 rows of brightness].
HUD_ReadFatigue(s, xa, ya, xb, yb) {
    static glyphs := [["0", 687, 14, "00000000B700000000003EFF5000000003DFFFE00000003EFFFFB0000003EFFFFFD000001EFFFFDFF60000BFFF903FFC0005FFFA000CFF400DFFD10006FF803FFF500003FFD07FFD000009FFF08FFB0005CFFFF07FFFDDFFFFFF802FFFFFFFFFF70007FFFFFFFA4000004ABBA6200000"]
        , ["1", 322, 7, "003000000EC10001FFC0000FFF4000CFF70008FF80008FF8000BFF8001FFF5006FFF200BFFD001FFF9004FFF3006FFD0002FF90000451000"]
        , ["2", 650, 13, "000014410000001BEFFFFE810007FFFFFFFFA0006FFFFFFFFF9002BDB867EFFF10000002CFFFD0000003DFFFF3000006FFFFE4000006FFFFB2000005FFFFB0000003EFFF700003708FFFC78AEFFF0AFFFFFFFFFFF08FFFFFFFFFFE02EFFFFEB85300004542000000"]
        , ["3", 562, 12, "0000000000000147ACEFFD108FFFFFFFFFA0DFFFFFFFFFF1FFFFFFFFFFC07B8FFFFFF910007FFFFC3000009FFFFE7000005FFFFFF70000039EFFFE100000005FFF70033447CFFF701FFFFFFFFE204FFFFFFFD3005FFFFEA50000013310000000"]
        , ["4", 582, 12, "0000000460000000000BF3000460000CFA000CF4000FFB000CFB000FF8000AFF103FFA5007FFA8BFFFF505FFFFFFFFF802EFFFFFFFA2003BCFFF910000000BFF200000000FFC000000001FF8000000000FFD000000000BFF5000000003EC2000"]
        , ["5", 580, 12, "00000000000000005C900000001BFFFCABBE02EFFFFFFFFF0AFFFFFFFFFF0BFFFFFFDB870CFFFF60000008FFFFF70000009FFFFF600000028DFFE3000000007FFA00045444BFFF000CFFFFFFFE0007FFFFFFF60000AFFFFC5000000013000000"]
        , ["6", 501, 11, "0000003000000006DF60000004FFFB000001DFFFE000007FFF7200000EFF60000005FFC0000000DFF60110004FFE3AFF6008FF7DFFFE20CFF8FFFFF80FFC9FFFFF80FFFFFFFFE20FFFFFFFD3009FFFFD8200006872000000"]
        , ["7", 576, 12, "0000000000002CFFFEB720008FFFFFFFE1009FFFFFFFFB004A888BDFFF000000000CFF000000000DFF000000368FFFBB02DFFFFFFFFF07FFFFFFFFFE05FFFFFF84200034EFFB00000003FFE100000007FF7000000006FF100000000143000000"]
        , ["8", 537, 11, "000014200000009FFFA09C00BFFFFF4FF05FFFFFF8BF08FF81FFAEF0AFF603CFFF06FFEAFFFFB00CFFFFFF80007FFFFC20000DFFFF900003FF9DFE00004FF34FF50004FFDCFF70000CFFFFF300004EFFFA00000027840000"]
        , ["9", 529, 11, "0000003300000007DFF800001CFFFFF4001DFFFFFFD008FFF92BFF30EFFDBEFFF80FFFFFFFFFC0DFFFFFFFE3039BB88FF700000006FF20000000AFF00000000DFB00000000FF800000003FF600000004FF20000000185000"]
        , [".", 229, 5, "00000000000000000000000000000000000000000000000000000000000068500FFF00FFC008C300"]
        , ["%", 644, 13, "00000000000000001A90000019001DFE00001CF01DFFF5001CFE09FB8FB01DFF50EFFFFE1CFE400AFFFD5CFE300004531CFE300000001CFE321000002DFE34EC00003EFD26FFE1001EFD24FFDF7009FF20CFAAFD00EFB00EFFFFB00FF5006EFC7100230000000000"]]
    static pics := "", walled := false

    if (!IsObject(pics)) {
        pics := []

        for _, p in glyphs {
            px := []
            Loop, Parse, % p[4]
                px.Push((InStr("0123456789ABCDEF", A_LoopField) - 1) / 15)
            pics.Push({ch: p[1], adv: p[2] / 1000, w: p[3], px: px})
        }
    }

    xa := Max(0, xa), ya := Max(0, ya), xb := Min(s.w - 1, xb), yb := Min(s.h - 1, yb)
    w := xb - xa + 1, h := yb - ya + 1
    if (w < 40 or h < 8)
        return ""

    ink := [], y := ya

    while (y <= yb) {
        x := xa

        while (x <= xb) {
            ink.Push(HUD_TextInk(HUD_Px(s, x, y))), x++
        }

        y++
    }

    ; the wall was there last time, so it most likely still is
    if (walled and !(walled := HUD_FatigueWall(s, xa, ya, ink, w, h)) or !walled) {
        r := HUD_FatigueText(ink, w, h, pics)
        if (r != "" or !(walled := HUD_FatigueWall(s, xa, ya, ink, w, h)))
            return r
    }

    return HUD_FatigueText(ink, w, h, pics, 2)
}

; A wall behind it can have nearly the color of the letters (217,188,161 and 225,180,162, 29 Dec 2026). It comes in from the
; edge and the letters have a dark line around them, so it is followed from there as long as the color stays the same. Bits of it
; inside of the letters are found by the color. true = something was taken out
HUD_FatigueWall(s, xa, ya, ink, w, h) {
    todo := [], n := w * h, found := 0, green := 0, blue := 0, light := 0, wall := {}

    Loop, % w
        todo.Push([A_Index, ""], [n - w + A_Index, ""])
    Loop, % h
        todo.Push([(A_Index - 1) * w + 1, ""], [A_Index * w, ""])

    while (todo.Length()) {
        one := todo.Pop(), i := one[1], from := one[2]
        if (i < 1 or i > n or !ink[i] or wall[i])
            continue

        x := Mod(i - 1, w), c := HUD_Px(s, xa + x, ya + (i - 1) // w), r := c >> 16, g := c >> 8 & 255, b := c & 255
        if (from != "" and Abs(r - (from >> 16)) + Abs(g - (from >> 8 & 255)) + Abs(b - (from & 255)) > 14)
            continue

        wall[i] := 1, found++, light += r, green += g / r, blue += b / r
        todo.Push([i - w, c], [i + w, c])
        if (x > 0)
            todo.Push([i - 1, c])
        if (x < w - 1)
            todo.Push([i + 1, c])
    }

    if (found < h)
        return false

    green /= found, blue /= found, light /= found
    same := Abs(green - 0.8) + Abs(blue - 0.72) < 0.04
    if (same and Abs(light - 225) < 15)  ; exactly the color of the letters: rather no number than a wrong one
        return false

    ; one pixel more, there the wall mixes with the dark line
    for i in wall
        for _, d in [0, 1, -1, w, -w]
            if (i + d > 0 and i + d <= n)
                ink[i + d] := 0

    for i, v in ink {
        if (!v)
            continue
        c := HUD_Px(s, xa + Mod(i - 1, w), ya + (i - 1) // w), r := c >> 16, g := (c >> 8 & 255) / r, b := (c & 255) / r
        if (same ? Abs(r - light) < Abs(r - 225) : Abs(g - green) + Abs(b - blue) < Abs(g - 0.8) + Abs(b - 0.72))
            ink[i] := 0
    }

    return true
}

; The number in the picture of the text (ink), "" = not readable. sure = only with the % sign behind it, 2 = and
; only when every digit is clear
HUD_FatigueText(ink, w, h, pics, sure := false) {
    cols := []
    for i, v in ink
        if (v > 0.6)
            x := Mod(i - 1, w) + 1, cols[x] := (cols[x] ? cols[x] : 0) + 1

    ; "Body Fatigue:" ends at the widest gap
    x0 := "", last := "", gap := 0, colon := "", gaps := []

    Loop, % w
    {
        if (!cols[A_Index] or (cols[A_Index] < 2 and !cols[A_Index - 1] and !cols[A_Index + 1]))  ; nothing, or one single pixel of the background
            continue
        if (x0 = "")
            x0 := A_Index - 1
        else if (last - x0 > 30 and A_Index - 1 - last > Max(12, (last - x0) * 0.2))
            break  ; far away, not part of the text
        else if (A_Index - 1 - last > 1) {
            gaps.Push([A_Index - 1 - last, last])
            if (A_Index - 1 - last > gap)
                gap := A_Index - 1 - last, colon := last
        }

        last := A_Index - 1
    }

    ; a popup can darken the number, then the widest gap is the one after "Body" and the text ends at the colon
    if (colon != "" and last - colon > (colon - x0) * 1.2)
        colon := last
    if (colon = "")
        return ""

    r := HUD_FatigueFrom(ink, w, h, pics, x0, colon, sure)

    ; something in the same color behind the text: the number starts after one of the other gaps
    Loop, 3
    {
        if (r != "")
            break

        best := 0
        for i, one in gaps
            if (one[1] > best and one[2] != colon and !one[3])
                best := one[1], at := i
        if (best < 3)
            break

        gaps[at][3] := true, r := HUD_FatigueFrom(ink, w, h, pics, x0, gaps[at][2], sure ? sure : true)
    }

    return r
}

; Reads the number behind the colon. sure = only with the percent sign after it
HUD_FatigueFrom(ink, w, h, pics, x0, colon, sure := false) {
    static lastSize := "", lastDy := ""

    if (colon - x0 < 30)
        return ""

    percent := false
    size := (colon - x0 + 1) / 6.53, top := ""
    y := 0

    while (y < h and top = "") {
        n := 0, x := x0
        while (x <= colon)
            n += ink[y * w + x + 1] > 0.6 ? 1 : 0, x++
        if (n >= 2)
            top := y
        y++
    }

    if (top = "")
        return ""

    pen := x0 + 0.03 * size + 6.909 * size, y0 := top - 0.375 * size, text := "", all := [0, -0.6, 0.6, -1.2, 1.2], from := pen

    ; the height is the same as last time, so try only that one first
    dys := (lastDy != "" and Abs(size - lastSize) < 0.2) ? [lastDy] : all

    Loop, 7
    {
        first := (A_Index = 1)

        Loop, 2
        {
            best := sure = 2 ? 0.64 : 0.55, hit := ""

            for _, p in pics
                for _, dy in dys
                    for _, dx in [0, -0.7, 0.7] {
                        r := HUD_GlyphScore(ink, w, h, p, pen + dx, y0 + dy, size)
                        if (r > best)
                            best := r, hit := p, bx := dx, by := dy
                    }
            if (!first or dys.Length() > 1 or best >= 0.8)
                break

            dys := all  ; not sure, so try every height
        }

        if (!hit)
            return ""
        if (first)
            lastSize := size, lastDy := by, from += bx, fromY := y0 + by
        if (hit.ch = "%") {
            percent := true
            break
        }

        text .= hit.ch, pen += hit.adv * size + bx * 0.5, y0 += by, dys := [0]
    }

    if (sure and !percent)
        return ""

    ; with something behind the text it can start one digit too late: 33.02 was read as 3.02 (26 Dec 2026). There is a colon
    ; in front of the number, so a digit there belongs to it
    Loop, 2
    {
        best := 0.7, hit := ""

        for _, p in pics
            if (p.ch != "." and p.ch != "%")
                for _, dx in [0, -0.7, 0.7, -1.4, 1.4] {
                    r := HUD_GlyphScore(ink, w, h, p, from - p.adv * size + dx, fromY, size)
                    if (r > best)
                        best := r, hit := p, bx := dx
                }
        if (!hit)
            break

        text := hit.ch text, from += bx - hit.adv * size
    }

    ; the game always writes two digits behind the dot, only 0% has none. The popup of an event made 66 out of 22.60 (31 Dec 2026)
    return RegExMatch(text, "^(0|\d{1,3}\.\d\d)$") and text <= 100 ? text + 0 : ""
}

; How well a character fits at this place, 1 = the same.
HUD_GlyphScore(ink, w, h, p, x0, y0, size) {
    k := size / 20, n := 0, sa := 0, sb := 0, saa := 0, sbb := 0, sab := 0, i := 0

    Loop, 16
    {
        fy := y0 + 0.35 * size + (A_Index - 0.5) * k - 0.5, iy := Floor(fy), fy -= iy

        Loop, % p.w
        {
            i++, fx := x0 + (A_Index - 0.5) * k - 0.5, ix := Floor(fx), fx -= ix, vb := 0
            if (ix >= 0 and ix + 1 < w and iy >= 0 and iy + 1 < h) {
                o := iy * w + ix + 1
                vb := (ink[o] * (1 - fx) + ink[o + 1] * fx) * (1 - fy) + (ink[o + w] * (1 - fx) + ink[o + w + 1] * fx) * fy
            }

            va := p.px[i], n++, sa += va, sb += vb, saa += va * va, sbb += vb * vb, sab += va * vb
        }
    }

    d := Sqrt((n * saa - sa * sa) * (n * sbb - sb * sb))
    return d > 0 ? (n * sab - sa * sb) / d : 0
}
