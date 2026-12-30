; ============================================================
; macro/game/hud/status.ahk
; The icons of drinks under the bars.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Is this drink active? true / false, or "" when the bars can not be seen.
; name: "Protein", "Scalar", "Fat Burner", "BCAA"
HUD_HasStatus(name) {
    s := HUD_Grab(0.6, 0.5)
    if (!s)
        return ""
    r := HUD_FindStatus(s, name)
    HUD_Free(s)
    ; scalar and fat burner match very well when they are there, so be strict with them
    return r = "" ? "" : r >= ((name = "Scalar" or name = "Fat Burner") ? 0.8 : 0.64)
}

; Best match of the icon in the row under the bars, 0-1.
; quick = only where the first 8 icons are, for a fight
HUD_FindStatus(s, name, quick := false) {
    ; 7x7 colors, 4 px apart, from the middle of the icon on a 1920x1080 screen
    static icons := {"Protein": "514223E7AA25B5851DB5861DC69220D89F23242735E9AE30D19C2A1C00031E0003573810FABB33A07925FDC03D5E3A142F00043000042A0104E6AE37FABD3CF8BE41120E051A16003A3100050400896924FFC443F8C14B110E05241F00131000000000856929F4BE4AC8A04A583D1E2400032600031E0003E6B9567B663846423FD2AD5FB09150AF9150B79753BA9A54272E45"
        , "Scalar": "140E15742B2F7E3236873C40924B4F714345151729201F1F2522225A2629873C408745492221212D2223212121262626452224873C403C2627583A3CAD73771818181B1B1B281F1F6831342A1F204614154B34362828282B2222211F1F271D1E201F1F6B02021B18181D17176A26291C19192424241D1D1D1D1616100F120C0E1C65272A68292D602C2F1E19193627281D1F38"
        , "Fat Burner": "564D55711010961616821212961616340C0C545C827F1F1F1804043109090504045E1112691616733738931F1F5713130C03034D17171D1212771C1C921F1F9021218F2121341616251515661919902121902121881F1F3415154213131F07072107078B1F1F871F1F6526276615150200006E17170200007118186844494A4856491111370D0D731818380D0D4D1B1B415285"
        , "BCAA": "2439581D8BF71569BC1569BC1771C91C83E8313F673084D7328CE5001E34001F35103C63389CFF2359904EA7FF1F49700015230016250013214595E44DA5FD5EAEFF0D18240204060F43670000003F75AB5EAEFF66B2FE0E1822132B3D2C8ED20000004477A963ACF64E81B42C4D6D01101B051623000E1762A2E334506F313D5D679ED75582B05582AF5684B35D8FC2344679"
        , "Mode": "6476842554753F6E8A51858C497A88416D8D01244124425264999A7EB9A882BAB472ABA275A8A1426B7C4E788B7BC7CE60ACE257A0F0276EBF2C6FA15C9AA8A3CDE698CEDF5EB7DB4FA2ED2676C43474A2D7F4FF7695A3C6ECED4099C3236EBF65B2FF80BEE9C9D4D4183340438EA06FB9B93285AB5FA8CD78B3C1225F7BAAB8BF1C5B7128868652907B3A827C1E73883F6374"}
    bar := HUD_FindStamina(s)
    if (!bar)
        return ""

    k := (bar.x2 - bar.x1) / 564, pts := []

    ; the order starts in the middle and at the sides, so a wrong place is dropped quickly
    for _, i in [25, 9, 13, 37, 41, 17, 33, 23, 27, 11, 39, 1, 7, 43, 49, 19, 31, 3, 5, 45, 47, 15, 21, 29, 35, 10, 12, 24, 26, 38, 40, 18, 32, 16, 20, 30, 34, 4, 46, 22, 28] {
        c := SubStr(icons[name], (i - 1) * 6 + 1, 6)
        pts.Push([Round((Mod(i - 1, 7) * 4 - 12) * k), Round(((i - 1) // 7 * 4 - 12) * k)
            , "0x" SubStr(c, 1, 2), "0x" SubStr(c, 3, 2), "0x" SubStr(c, 5, 2)])
    }

    total := pts.Length(), best := 0, step := k > 0.7 ? 2 : 1
    y := Round(bar.y + (quick ? 81 : 50) * k), yEnd := Min(s.h - 16 * k, bar.y + (quick ? 90 : 125) * k)
    if (quick)
        step := 1

    while (y <= yEnd) {
        x := Round(14 * k), xEnd := bar.x1 + 420 * k

        while (x <= xEnd) {
            if (quick and Abs(Mod((x - bar.x1) / k + 25, 45) - 22) > 3) {
                x += step
                continue
            }
            miss := 0

            for _, p in pts {
                c := NumGet(s.p + 0, ((y + p[2]) * s.w + x + p[1]) * 4, "UInt")
                if (Abs(((c >> 16) & 255) - p[3]) + Abs(((c >> 8) & 255) - p[4]) + Abs((c & 255) - p[5]) > 75)
                    if (++miss > total * 0.4)
                        break
            }

            ; a plain dark wall is like the dark parts of an icon (scalar), so its colors have to be there too
            if (1 - miss / total > best and HUD_IconColors(s, x, y, pts))
                best := 1 - miss / total
            x += step
        }

        y += step
    }

    return best
}

; Are at least half of the colored points of the icon right?
HUD_IconColors(s, x, y, pts) {
    n := 0, good := 0
    for _, p in pts {
        if (Max(p[3], p[4], p[5]) - Min(p[3], p[4], p[5]) < 40)
            continue
        c := HUD_Px(s, x + p[1], y + p[2])
        n++, good += Abs((c >> 16) - p[3]) + Abs(((c >> 8) & 255) - p[4]) + Abs((c & 255) - p[5]) <= 75
    }
    return n < 4 or good >= n / 2
}
