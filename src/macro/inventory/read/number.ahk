; ============================================================
; macro/inventory/read/number.ahk
; Reads the orange number of an item, x12 = 12.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; box is from INV_ReadBox. 1 = no number, "" = there is one but it can not be read
INV_Number(s, box, isSlot) {
    static cache := {}, seen := {}
    if (!box.label)
        return 1

    ; the orange pixels and the box around them
    x0 := Floor(box.x - box.size * 0.44), x1 := Ceil(box.x + box.size * 0.44), y := Floor(box.y + box.size * 0.2), yEnd := Floor(box.y + box.size * INV_NumberEnd(isSlot))
    ink := {}, l := 9999, r := 0, t := 9999, b := 0
    while (y <= yEnd) {
        x := x0
        while (x <= x1) {
            p := HUD_Px(s, x, y), v := ((p >> 16) - (p & 255)) / 160
            if (v > 0.12) {
                ink[y, x] := Min(1, v)
                if (v > 0.35)
                    l := Min(l, x), r := Max(r, x), t := Min(t, y), b := Max(b, y)
            }
            x++
        }
        y++
    }

    w := r - l + 1, h := b - t + 1
    if (w < 8 or w > 30 or h < 5 or h > 14)
        return ""

    px := [], key := w "x" h
    Loop, %h% {
        y := t + A_Index - 1
        Loop, %w%
            v := ink[y, l + A_Index - 1], px.Push(v ? v : 0), key .= Round((v ? v : 0) * 9)
    }
    if (seen.HasKey(key)) ; the same number again
        return seen[key]

    if (!cache.HasKey(w "x" h))
        cache[w "x" h] := INV_NumberPics(w, h)

    ; the 6 best ones again, moved by parts of a pixel
    order := ""
    for n, pic in cache[w "x" h]
        order .= Round(INV_Alike(px, pic) * 10000) "," n "`n"
    Sort, order, N R

    best := 0, second := 0, hit := ""
    Loop, Parse, order, `n
    {
        if (A_Index > 6 or A_LoopField = "")
            break
        n := StrSplit(A_LoopField, ",")[2], like := 0, full := INV_NumberFull(n)
        bl := 0, br := 0, bt := 0, bb := 0
        Loop, 2 { ; first sideways, then up and down
            wide := A_Index = 1
            for _, p1 in [0, 0.3, 0.6, 0.85]
                for _, p2 in [0, 0.3, 0.6, 0.85] {
                    now := wide ? INV_Alike(px, INV_NumberPic(full, w, h, p1, p2, 0.2, 0.2)) : INV_Alike(px, INV_NumberPic(full, w, h, bl, br, p1, p2))
                    if (now > like)
                        like := now, wide ? (bl := p1, br := p2) : (bt := p1, bb := p2)
                }
        }
        if (like > best)
            second := best, best := like, hit := n
        else if (like > second)
            second := like
    }
    return seen[key] := best >= 0.75 and best - second >= 0.025 ? hit : ""
}

; x2 to x99 in this size, only the ones that can be this wide
INV_NumberPics(w, h) {
    pics := {}
    Loop, 98 {
        full := INV_NumberFull(A_Index + 1)
        if (Abs(full.w / full.h / (w / h) - 1) > 0.25)
            continue

        pics[A_Index + 1] := INV_NumberPic(full, w, h)
    }
    return pics
}

; The number in w x h pixels. pl, pr, pt, pb = how much of the pixels at the left, right, top and bottom it leaves free
INV_NumberPic(full, w, h, pl := 0, pr := 0, pt := 0, pb := 0) {
    out := [], kx := full.w / (w - pl - pr), ky := full.h / (h - pt - pb), xs := []
    Loop, % w + 1
        xs.Push(Min(full.w, Max(0, (A_Index - 1 - pl) * kx)))
    Loop, %h% {
        ya := Min(full.h, Max(0, (A_Index - 1 - pt) * ky)), yb := Min(full.h, Max(0, (A_Index - pt) * ky)), was := ""
        for i, x in xs {
            now := INV_SumAt(full, x, yb) - INV_SumAt(full, x, ya)
            if (i > 1)
                out.Push(now - was)
            was := now
        }
    }
    return out
}

; The number in big, as sums from the top left corner, so any part of it is quick to add up
INV_NumberFull(n) {
    static all := {}, glyphs := ""
    if (all.HasKey(n))
        return all[n]

    if (!IsObject(glyphs)) { ; from Montserrat Black, 24 pixels: letter, how far to the next one, width, 22 rows
        glyphs := {}
        list := [["x", 15.48, 16, "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000009DDDDD4005DDDDD32EFFFFD12EFFFF8005FFFFFACFFFFB00009FFFFFFFFFE200001DFFFFFFFF40000003FFFFFFF8000000007FFFFFE000000000CFFFFFF700000009FFFFFFFF3000005FFFFFFFFFD10002EFFFFCFFFFFA001CFFFFD1AFFFFF609FFFFF301EFFFFE3444443000244444200000000000000000000000000000000"]
        , ["0", 16.61, 17, "0000000000000000000000000000000000000017BDECA4000000004EFFFFFFFB1000004FFFFFFFFFFC10001EFFFFFFFFFFF90007FFFFFCAEFFFFF200DFFFFE105FFFFF701FFFFF9000EFFFFB03FFFFF7000CFFFFC04FFFFF5000CFFFFD04FFFFF6000CFFFFD03FFFFF7000DFFFFC01FFFFFA001FFFFFA00CFFFFF308FFFFF6005FFFFFFEFFFFFE1000CFFFFFFFFFFF600002DFFFFFFFFF90000001AFFFFFFE60000000002699851000000000000000000000000000000000000000"]
        , ["1", 10.03, 11, "000000000000000000000078888888600DFFFFFFFA00DFFFFFFFA00DFFFFFFFA00ABBFFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000FFFFFA00000444443000000000000000000000000"]
        , ["2", 14.59, 15, "0000000000000000000000000000000005ACEEC94000003DFFFFFFFFB1004FFFFFFFFFFFC00EFFFFFFFFFFFF605DFFFB8CFFFFFA0005D6000EFFFFB000000001FFFFF900000000AFFFFF500000009FFFFFC0000000AFFFFFE2000001BFFFFFD2000001CFFFFFD2000002DFFFFFD3222202DFFFFFFFFFFFF24FFFFFFFFFFFFF24FFFFFFFFFFFFF24FFFFFFFFFFFFF2144444444444440000000000000000000000000000000"]
        , ["3", 14.74, 15, "0000000000000000000000000000002888888888888204FFFFFFFFFFFF404FFFFFFFFFFFF404FFFFFFFFFFFF403BBBBBDFFFFFA00000002DFFFFA00000002DFFFFA00000000BFFFFFC60000000BFFFFFFFB000000BFFFFFFFF8000008BBCFFFFFE0000000009FFFFF207A40001BFFFFF10EFFFDCEFFFFFD06FFFFFFFFFFFF60DFFFFFFFFFFFA006DFFFFFFFFE6000002589997400000000000000000000000000000000000"]
        , ["4", 17.09, 18, "0000000000000000000000000000000000000000000488888200000000002EFFFFC00000000000BFFFFE200000000006FFFFF700000000002EFFFFC00000000000CFFFFE200000000007FFFFF700000000003FFFFFC58888600000CFFFFE28FFFFB00008FFFFF708FFFFB0003FFFFFFFFFFFFFFFF06FFFFFFFFFFFFFFFF06FFFFFFFFFFFFFFFF06FFFFFFFFFFFFFFFF0255555555DFFFFD550000000000BFFFFB000000000000BFFFFB000000000000344443000000000000000000000000000000000000000"]
        , ["5", 14.86, 15, "00000000000000000000000000000000788888888882000EFFFFFFFFFF4000FFFFFFFFFFF4001FFFFFFFFFFF4002FFFFEBBBBBB3004FFFFB0000000005FFFFD9974000006FFFFFFFFFE50008FFFFFFFFFFF5009FFFFFFFFFFFE00699999BFFFFFF4000000005FFFFF603C610008FFFFF50AFFFDCEFFFFFF22FFFFFFFFFFFFA09FFFFFFFFFFFC104BFFFFFFFFF8100001479998510000000000000000000000000000000000"]
        , ["6", 15.86, 16, "000000000000000000000000000000000000016ACEECA61000006EFFFFFFFFE1000AFFFFFFFFFF90008FFFFFFFFFFF2003FFFFFFB779E9000AFFFFF6000001000EFFFFB3799610002FFFFFEFFFFFE6004FFFFFFFFFFFFF704FFFFFFFFFFFFFF24FFFFFF85AFFFFF62FFFFFB000EFFFF80DFFFFB000EFFFF807FFFFF84AFFFFF501DFFFFFFFFFFFD0003EFFFFFFFFFE300002AFFFFFFFB200000002689973000000000000000000000000000000000000"]
        , ["7", 15.48, 16, "0000000000000000000000000000000048888888888888708FFFFFFFFFFFFFD08FFFFFFFFFFFFFD08FFFFFFFFFFFFFD08FFFFDDDEFFFFFA08FFFF300DFFFFF308FFFF304FFFFFC002444410BFFFFF6000000002FFFFFE0000000009FFFFF8000000001EFFFFF2000000006FFFFFA000000000DFFFFF4000000004FFFFFD000000000BFFFFF6000000002FFFFFE1000000009FFFFF9000000000344444100000000000000000000000000000000000000"]
        , ["8", 16.27, 17, "0000000000000000000000000000000000000049CDEDA610000002CFFFFFFFFD400001DFFFFFFFFFFF40007FFFFFEEFFFFFC000BFFFFE10BFFFFF000CFFFFC008FFFFF1008FFFFF65EFFFFC0001DFFFFFFFFFFF400007FFFFFFFFFFB00006FFFFFFFFFFFFA001EFFFFE65CFFFFF505FFFFF6002FFFFF905FFFFF5001FFFFFA03FFFFFD43AFFFFF800CFFFFFFFFFFFFE2002EFFFFFFFFFFF500001AFFFFFFFFB3000000015899862000000000000000000000000000000000000000"]
        , ["9", 15.86, 16, "0000000000000000000000000000000000028CDECA500000007FFFFFFFFD400008FFFFFFFFFFF4003FFFFFFFFFFFFE108FFFFF404FFFFF70AFFFFC000CFFFFC0AFFFFE101EFFFFF17FFFFFD9DFFFFFF22EFFFFFFFFFFFFF205FFFFFFFFFFFFF1004CFFFFDDFFFFE0000024421EFFFFB000430002CFFFFF6000DFDBCFFFFFFD0006FFFFFFFFFFF3000EFFFFFFFFFE40002BFFFFFFFF920000002689985100000000000000000000000000000000000000"]]
        for _, g in list
            glyphs[g[1] ""] := g
    }

    rows := [], pen := 0, right := 0
    Loop, 22
        rows.Push([])
    Loop, Parse, % "x" n
    {
        g := glyphs[A_LoopField ""], at := Round(pen), pen += g[2]
        Loop, Parse, % g[4]
            if (A_LoopField != "0") {
                x := at + Mod(A_Index - 1, g[3]) + 1, y := (A_Index - 1) // g[3] + 1
                rows[y, x] := Min(15, (rows[y, x] ? rows[y, x] : 0) + InStr("123456789ABCDEF", A_LoopField))
            }
    }

    ; cut to what is drawn
    l := 999, r := 0, t := 999, b := 0
    for y, row in rows
        for x, v in row
            if (v >= 6)
                l := Min(l, x), r := Max(r, x), t := Min(t, y), b := Max(b, y)

    f := {w: r - l + 1, h: b - t + 1, sum: []}
    f.sum[0] := []
    Loop, % f.w + 1
        f.sum[0, A_Index - 1] := 0
    Loop, % f.h {
        y := A_Index, line := 0, f.sum[y] := [], f.sum[y, 0] := 0
        Loop, % f.w
            v := rows[t + y - 1, l + A_Index - 1], line += v ? v : 0, f.sum[y, A_Index] := f.sum[y - 1, A_Index] + line
    }
    return all[n] := f
}

INV_SumAt(f, x, y) {
    xi := Min(Floor(x), f.w - 1), yi := Min(Floor(y), f.h - 1), x -= xi, y -= yi
    return (f.sum[yi, xi] * (1 - x) + f.sum[yi, xi + 1] * x) * (1 - y) + (f.sum[yi + 1, xi] * (1 - x) + f.sum[yi + 1, xi + 1] * x) * y
}

; 1 = the same picture
INV_Alike(a, b) {
    n := a.Length(), sa := 0, sb := 0, saa := 0, sbb := 0, sab := 0
    for i, v in a
        q := b[i], sa += v, sb += q, saa += v * v, sbb += q * q, sab += v * q
    d := Sqrt((n * saa - sa * sa) * (n * sbb - sb * sb))
    return d > 0 ? (n * sab - sa * sb) / d : 0
}
