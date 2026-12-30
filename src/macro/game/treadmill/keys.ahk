; ============================================================
; macro/game/treadmill/keys.ahk
; The keys w a s d on the treadmill and the circles of the bench.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Keys and circles
; ------------------------------------------------------------

; The key to press: {key, x, y} or ""
TM_Key(s) {
    fw := HUD_FitW(s), fh := HUD_FitH(s), white := fh < 640 ? 115 : fh < 850 ? 145 : 190  ; thin letters are not fully white in a small window

    for _, t in TM_Shapes(s, s.w / 2 - fw * 0.25, s.h / 2 - fh * 0.3, s.w / 2 + fw * 0.28, s.h / 2 + fh * 0.02, fh * 0.018, fh * 0.05, white) {
        dark := 0
        for _, q in [[-1.3, -1.3], [0, -1.3], [1.3, -1.3], [-1.3, 0], [1.3, 0], [-1.3, 1.3], [0, 1.3], [1.3, 1.3]] {
            c := HUD_Px(s, Round(t.x + q[1] * t.h), Round(t.y + q[2] * t.h))
            dark += Max(c >> 16, c >> 8 & 255, c & 255) < 150 and !(Abs((c >> 16) - 90) < 5 and Abs((c & 255) - 90) < 5)  ; 90 = a button
        }

        if (dark < 7)  ; the letter is on a dark square
            continue

        best := 0, key := ""

        for k in {w: 1, a: 1, s: 1, d: 1} {
            f := TM_Like(t, k)
            if (f > best)
                best := f, key := k
        }

        if (best >= (fh < 850 ? 0.6 : 0.7))
            return {key: key, x: t.x, y: t.y, score: best}
    }

    return ""
}

; For the weights: the yellow circle to click, {x, y} or "". Only its middle is looked at (178,175,64), the rest is
; see-through and the white ring around it gets smaller.
TM_Circle(s) {
    fw := HUD_FitW(s), fh := HUD_FitH(s), st := Max(1, Round(fh / 300)), on := {}, y := Round(s.h / 2 - fh * 0.32), yb := Round(s.h / 2 + fh * 0.245), xa := Round(s.w / 2 - fw * 0.25), xb := Round(s.w / 2 + fw * 0.25), p := s.p, w := s.w

    while (y < yb) {  ; stops above the Leave button
        x := xa

        while (x < xb) {
            c := NumGet(p + 0, (y * w + x) * 4, "UInt"), r := c >> 16 & 255

            if (r > 154 and r < 188) {
                g := c >> 8 & 255, b := c & 255
                if (g > 150 and g < 186 and r - g < 10 and g - r < 6 and b > 50 and b < 78)
                    on[y * 10000 + x] := 1
            }

            x += st
        }

        y += st
    }

    best := "", most := 0

    while (on.Count()) {
        for k in on
            break

        todo := [k], on.Delete(k), n := 0, x1 := y1 := 99999, x2 := y2 := 0

        while (todo.Length()) {
            k := todo.Pop(), y := k // 10000, x := Mod(k, 10000), n++
            x1 := Min(x1, x), x2 := Max(x2, x), y1 := Min(y1, y), y2 := Max(y2, y)
            for _, d in [st, -st, st * 10000, -st * 10000]
                if (on.HasKey(k + d))
                    on.Delete(k + d), todo.Push(k + d)
        }

        a := x2 - x1 + st, h := y2 - y1 + st
        if (a > fh * 0.018 and h > fh * 0.018 and a < fh * 0.1 and h < fh * 0.1 and a < h * 1.7 and h < a * 1.7 and n * st * st > a * h * 0.5 and n > most)
            most := n, best := {x: Round((x1 + x2) / 2), y: Round((y1 + y2) / 2)}
    }

    return best
}

; ------------------------------------------------------------
; Comparing shapes
; ------------------------------------------------------------

; White shapes with a height between ha and hb
TM_Shapes(s, xa, ya, xb, yb, ha, hb, white) {
    out := [], seen := {}, p := s.p, w := s.w, dy := Max(1, Floor(ha / 4)), dx := Max(1, Round(HUD_FitW(s) * 0.0014)), most := hb * hb * 1.5
    xa := Round(xa), xb := Round(xb), y := Round(ya)

    while (y < yb) {
        x := xa

        while (x < xb) {
            c := NumGet(p + 0, (y * w + x) * 4, "UInt")

            if ((c & 255) >= white and (c >> 8 & 255) >= white and (c >> 16 & 255) >= white and !seen.HasKey(y * 10000 + x)) {
                todo := [y * 10000 + x], seen[y * 10000 + x] := 1, pts := [], x1 := x2 := x, y1 := y2 := y

                while (todo.Length() and pts.Length() < most) {
                    k := todo.Pop(), ky := k // 10000, kx := Mod(k, 10000), pts.Push(k)
                    x1 := Min(x1, kx), x2 := Max(x2, kx), y1 := Min(y1, ky), y2 := Max(y2, ky)

                    for _, o in [1, -1, 10000, -10000, 10001, -10001, 9999, -9999] {
                        q := k + o
                        if (seen.HasKey(q))
                            continue

                        qx := Mod(q, 10000), qy := q // 10000
                        if (qx < 0 or qx >= w or qy < 0 or qy >= s.h)
                            continue

                        c := NumGet(p + 0, (qy * w + qx) * 4, "UInt")
                        if ((c & 255) >= white and (c >> 8 & 255) >= white and (c >> 16 & 255) >= white)
                            seen[q] := 1, todo.Push(q)
                    }
                }

                h := y2 - y1 + 1, wide := x2 - x1 + 1
                if (!todo.Length() and h >= ha and h <= hb and wide > h * 0.4 and wide < h * 2.2)
                    out.Push({x: Round((x1 + x2) / 2), y: Round((y1 + y2) / 2), w: wide, h: h, x1: x1, y1: y1, pts: pts})
            }

            x += dx
        }

        y += dy
    }

    return out
}

; The shape as 10 x 10 fields, each 0 to 9 (how full it is)
TM_Grid(t) {
    n := [], all := [], out := ""
    Loop, 100
        n[A_Index] := 0, all[A_Index] := 0
    Loop, % t.w * t.h {
        i := A_Index - 1
        all[(i // t.w) * 10 // t.h * 10 + Mod(i, t.w) * 10 // t.w + 1]++
    }

    for _, k in t.pts
        n[(k // 10000 - t.y1) * 10 // t.h * 10 + (Mod(k, 10000) - t.x1) * 10 // t.w + 1]++
    Loop, 100
        out .= all[A_Index] ? Min(9, Floor(n[A_Index] * 10 / all[A_Index])) : 0
    return out
}

; 0 to 1: how much a shape looks like w, a, s, d (Montserrat, the font of the game) or the hand
TM_Like(t, name) {
    static pic := {w: "6000440006600066000642006600242401551042060322306006050050600516006150034500643001830038000081001800", a: "0000760000000278100000063360000018008000005400550000900009000485555840083333348036000000738100000028", s: "0268888751393000014076000000005810000000059753100000013579610000000178000000004975100003951478888730", d: "9999886200900000385090000000839000000037900000000990000000099000000038900000008390000038509888986200", hand: "0006400000000860000000086000000008644200500899481379189999390869999999019999999700299999920008999940"}
    static wide := {w: 1.471, a: 1.007, s: 0.725, d: 0.936, hand: 0.831}
    if (!t.grid)
        t.grid := TM_Grid(t)
    a := t.grid, b := pic[name], ma := 0, mb := 0, ab := 0, aa := 0, bb := 0
    Loop, 100
        ma += SubStr(a, A_Index, 1) / 100, mb += SubStr(b, A_Index, 1) / 100
    Loop, 100
        da := SubStr(a, A_Index, 1) - ma, db := SubStr(b, A_Index, 1) - mb, ab += da * db, aa += da * da, bb += db * db
    return (aa and bb) ? ab / Sqrt(aa * bb) - Abs(Ln(t.w / t.h / wide[name])) * 0.5 : 0
}
