; ============================================================
; macro/inventory/read/slots.ahk
; Finds the slots of the hotbar. They have the same pixel size in every window, so they are searched, not assumed.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The slots
; ------------------------------------------------------------

; Finds the slots. With the inventory open all 10 are shown. With it CLOSED the game
; hides the empty ones and moves the rest together, so the number on each slot is read.
; Returns {x: {slot: center}, y, size, count} or "".
; upTo = last slot number that is needed, reading fewer numbers is faster.
INV_FindSlots(s, upTo := 10) {
    mid := s.w / 2, y := s.h - 3, stop := Max(0, s.h - 220)

    while (y > stop) {
        runs := INV_Runs(s, y, Max(0, Floor(mid - 385)), Min(s.w - 1, Ceil(mid + 385)), 48, 68)
        n := runs.Length()

        if (n) {
            size := runs[1][2] - runs[1][1] + 3, cy := Round(y + 3 - size / 2)

            if (INV_IsHotbar(s, runs, y - size * 0.8)) {
                if (n < 10) {  ; the edge is see-through: on some floors only the one in the middle has the right color there
                    better := INV_MoreSlots(s, runs, y, size)
                    if (better.y > y - 7)
                        size := better.runs[1][2] - better.runs[1][1] + 3, cy := Round(better.y + 3 - size / 2)
                    runs := better.runs, n := runs.Length()
                }

                xs := {}, last := 0

                for i, r in runs {
                    cx := Round((r[1] + r[2]) / 2)
                    slot := n = 10 ? i : INV_SlotNumber(s, cx, cy, last)
                    if (!slot)
                        return ""

                    xs[slot] := cx, last := slot
                    if (slot >= upTo)
                        break
                }

                return {x: xs, y: cy, size: size, count: n}
            }
        }

        y--
    }

    return ""
}

; Are these pieces the hotbar? It is always in the middle, the slots have the same gaps and are as high as they are wide.
INV_IsHotbar(s, runs, yTop) {
    n := runs.Length()
    if (!n or Abs((runs[1][1] + runs[n][2]) / 2 - s.w / 2) > 12)
        return false

    Loop, % n - 1
    {
        gap := (runs[A_Index + 1][1] + runs[A_Index + 1][2] - runs[A_Index][1] - runs[A_Index][2]) / 2
        if (gap < 62 or gap > 78)
            return false
    }

    return INV_IsBg(HUD_Px(s, runs[1][2] - 3, Round(yTop)))
}

; The first row does not always show all slots (30 Dec 2026: only slot 2 of 3, so slot 1 was "empty").
; Looks right above it and between the number and the name, the row with the most slots wins: {runs, y}
INV_MoreSlots(s, runs, y, size) {
    best := {runs: runs, y: y}, mid := s.w / 2

    for _, up in [1, 2, 3, 4, 5, 6, size * 0.6, size * 0.62, size * 0.64, size * 0.66, size * 0.68] {
        row := Round(y - up), more := INV_Runs(s, row, Max(0, Floor(mid - 385)), Min(s.w - 1, Ceil(mid + 385)), 48, 68)
        if (more.Length() > best.runs.Length() and INV_IsHotbar(s, more, y - size * 0.8))
            best := {runs: more, y: row}
    }

    return best
}

; Reads the number in the corner of a slot. Slots are in order, so it is above "last".
INV_SlotNumber(s, cx, cy, last) {
    static pics := ["2222222222222222222222EFF32222227CF322222229F322222229F322222229F322222229F322222229F322222229F32222222222222222222222222222222222"
        , "2222222222222222222225CFE722222BD9DF422222326F62222222BF32222229F82222228F92222227FE8852222BFFFF9222222222222222222222222222222222"
        , "222222222222222222222BFFFF42222688FD3222222BE42222224FFA22222235AF622223224F82222CC9CF522228DFE72222222222222222222222222222222222"
        , "22222222222222222222222CD32222227F62222223EB2222222BE4A722226F94EA3222BFFFFFB2225666FB52222222FA2222222222222222222222222222222222"
        , "2222222222222222222223FFFF422224FA88322225F632222226FFFB32222466AF822223223FA2222AC9CF622227DFE92222222222222222222222222222222222"
        , "22222222222222222222224BFE922223DE99622227F632222229FCFE62222AFB6DE22228F529F32224FB7DD222226DFC4222222222222222222222222222222222"
        , "222222222222222222222CFFFFC2222CD89FB2222A928F62222222DE22222225F922222229F42222222EC22222226F722222222222222222222222222222222222"
        , "222222222222222222222229EFC422226FA7EC22227F62CD22223EFFF822228F75CE2222AF229F42228F97DE222229EFC522222222222222222222222222222222"
        , "2222222222222222222223AFE8222229F89F72222CC22EC2222BE46FD22224EFFED22222354EB22223A8CF522226EFD62222222222222222222222222222222222"
        , "22222222222222222222226DFB322223EDAFB22228F529F4222AF227F6222AF227F62228F529F42223ED9FC222226DFB3222222222222222222222222222222222"]
    static nums := ""

    if (!IsObject(nums)) {
        nums := []

        for _, pic in pics {
            px := [], sa := 0, saa := 0
            Loop, Parse, pic
                va := InStr("0123456789ABCDEF", A_LoopField) - 1, px.Push(va), sa += va, saa += va * va
            nums.Push({px: px, sa: sa, saa: saa})
        }
    }

    ; first exactly at its place, that is right nearly always and 25 times faster
    cell := [], sb := 0, sbb := 0
    Loop, 130
        k := A_Index - 1, vb := (HUD_Px(s, cx - 27 + Mod(k, 10), cy - 25 + k // 10) & 255) / 17, cell.Push(vb), sb += vb, sbb += vb * vb
    top := 0.93, slot := 0

    for i, d in nums {
        if (i <= last)
            continue

        sab := 0
        for k, va in d.px
            sab += va * cell[k]
        q := Sqrt((130 * d.saa - d.sa * d.sa) * (130 * sbb - sb * sb)), r := q > 0 ? (130 * sab - d.sa * sb) / q : 0
        if (r > top)
            top := r, slot := i
    }

    if (slot)
        return slot

    best := 0.6

    for i, pic in pics {
        if (i <= last)
            continue

        Loop, 25
        {
            ox := Mod(A_Index - 1, 5) - 2, oy := (A_Index - 1) // 5 - 2
            n := 0, sa := 0, sb := 0, saa := 0, sbb := 0, sab := 0

            Loop, Parse, pic
            {
                k := A_Index - 1, va := InStr("0123456789ABCDEF", A_LoopField) - 1
                vb := (HUD_Px(s, cx - 27 + ox + Mod(k, 10), cy - 25 + oy + k // 10) & 255) / 17
                n++, sa += va, sb += vb, saa += va * va, sbb += vb * vb, sab += va * vb
            }

            d := Sqrt((n * saa - sa * sa) * (n * sbb - sb * sb))
            r := d > 0 ? (n * sab - sa * sb) / d : 0
            if (r > best)
                best := r, slot := i
        }
    }

    return slot
}

; ------------------------------------------------------------
; Colors
; ------------------------------------------------------------

; Slot background: dark grey, or gold when the item is in the hand. Both get lighter to the edges:
; grey 36 to 48, gold 71,55,23 to 95,74,31, always in the same mix of colors. Both ranges have to end
; at the same place, or the slots seem to end too high and their numbers can not be read.
; Brown wood floors (64,38,14) have less green than gold.
INV_IsBg(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    if (Abs(r - g) <= 4 and Abs(g - b) <= 4)
        return (r >= 32 and r <= 48)
    return (r >= 62 and r <= 95 and Abs(g - r * 0.774) <= 4 and Abs(b - r * 0.326) <= 4)
}

INV_IsOrange(c) {
    r := c >> 16, g := (c >> 8) & 255, b := c & 255
    return (r >= 120 and r - b >= 70 and g >= r * 0.55 and g <= r * 0.85)
}

; Unbroken pieces of slot background on one row: [[x1, x2], ...]
INV_Runs(s, y, xa, xb, lenMin, lenMax) {
    runs := [], start := "", x := xa, at := s.p + y * s.w * 4

    while (x <= xb + 1) {
        ok := false
        if (x <= xb and x >= 0 and x < s.w and y >= 0 and y < s.h) {  ; the rule of INV_IsBg, written out because it is much faster
            c := NumGet(at + x * 4, "UInt"), r := (c >> 16) & 255, g := (c >> 8) & 255, b := c & 255
            ok := (Abs(r - g) <= 4 and Abs(g - b) <= 4) ? (r >= 32 and r <= 48) : (r >= 62 and r <= 95 and Abs(g - r * 0.774) <= 4 and Abs(b - r * 0.326) <= 4)
        }

        if (ok) {
            if (start = "")
                start := x
        } else if (start != "") {
            if (x - start >= lenMin and x - start <= lenMax)
                runs.Push([start, x - 1])
            start := ""
        }

        x++
    }

    return runs
}
