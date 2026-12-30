; ============================================================
; macro/game/treadmill/screens.ahk
; Which screen of the treadmill or the bench is open.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Which treadmill screen is open? {state, ...}
;   "stat"  - pick a stat: stats = [Stamina, Running Speed]
;   "level" - pick a level: levels = 5 buttons from the top, each with ok (false = red number)
;   "start" - the green hand: hand
;   "run"   - running, only the wide Leave button
;   ""      - none of them, so most likely not on a treadmill
; leave = the red button or "". Everything has x and y (middle, client pixels).
TM_Look() {
    s := HUD_Grab()
    if (!s)
        return {state: ""}
    v := TM_Parse(s)
    HUD_Free(s)
    return v
}

TM_Parse(s) {
    v := {state: "", leave: "", w: s.w, h: s.h}, fw := HUD_FitW(s), fh := HUD_FitH(s)
    for _, b in TM_Buttons(s, 149, 73, 73, 0.045)  ; its text is almost as high as the button
        if (Abs(b.x - s.w / 2) < fw * 0.03 and b.w > fw * 0.05 and b.w < fw * 0.2)
            v.leave := b
    left := "", right := "", mid := []

    for _, b in TM_Buttons(s, 90, 90, 90) {
        if (b.w < fw * 0.09 or b.w > fw * 0.3)
            continue
        if (Abs(b.x - s.w / 2) < fw * 0.02)
            mid.Push(b)
        else if (b.x < s.w / 2)
            left := b
        else
            right := b
    }

    if (mid.Length() >= 4) {
        for _, b in mid
            b.ok := !TM_RedNumber(s, b)
        v.state := "level", v.levels := mid
    } else if (left and right and Abs(left.y - right.y) < fh * 0.02 and !mid.Length()) {
        v.state := "stat", v.stats := [left, right]
    } else if (hand := TM_GreenHand(s)) {
        v.state := "start", v.hand := hand
    } else if (v.leave.w > fw * 0.1) {  ; wide = running, narrow = in a menu
        v.state := "run"
    } else if (v.leave and v.leave.y < s.h / 2 + fh * 0.12 and !mid.Length()) {  ; stat menu, but its buttons are too small to read
        y := Round(v.leave.y - fh * 0.074)
        v.state := "stat", v.stats := [{x: Round(s.w / 2 - fw * 0.083), y: y}, {x: Round(s.w / 2 + fw * 0.083), y: y}]
    }

    return v
}
