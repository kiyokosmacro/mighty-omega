; ============================================================
; macro/trainings/treadmill/getting-on.ahk
; Gets on the treadmill or the bench, and off again.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Getting on
; ------------------------------------------------------------

; Gets on the treadmill in front of him. Right behind it the game shows no white hand, so first a click in the
; middle of the screen (the old macro did that), then small steps forward until the hand shows.
; way remembers what worked: "middle" or "hand". Returns true when the menu is there.
; bench = true: every hand counts and it is clicked first. In front of a bench the hand is often far to the side (29 Dec 2026:
; 405 of 1920 pixels), it was taken for another machine and he walked away from it
TM_GetOn(ByRef way, midY := 0.473, bench := false) {  ; midY = how high the click in the middle is, the bench needs it lower
    side := bench ? 1 : 0.12  ; how far beside the middle the hand may be

    Loop, 2
    {
        ; the click in the middle works right behind it and on it, so do not look for the hand first
        if (way = "middle" and A_Index = 1 and !bench) {
            c := HUD_Client(HUD_Window())
            TM_Log("click in the middle")
            TM_Click({x: Round(c.w / 2 + HUD_FitW(c) * 0.011), y: Round(c.h / 2 + HUD_FitH(c) * (midY - 0.5))}, true)
            if (TM_WaitGone("", 2000) != "")
                return true
        }

        s := HUD_Grab(), hand := s ? TM_WhiteHand(s, bench) : "", c := HUD_Client(HUD_Window())
        HUD_Free(s)

        if (hand and Abs(hand.x - c.w / 2) < HUD_FitW(c) * side) {  ; further away it is another treadmill
            TM_Log("white hand at " hand.x "," hand.y)
            TM_Click(hand)
            if (TM_WaitGone("", 4000) != "")
                return true
        }

        if (way = "middle") {
            TM_Log("click in the middle")
            TM_Click({x: Round(c.w / 2 + HUD_FitW(c) * 0.011), y: Round(c.h / 2 + HUD_FitH(c) * (midY - 0.5))})
            if (TM_WaitGone("", 3000) != "")
                return true
        }

        Loop, 8
        {
            Sendinput, % sw("w", "down")
            Sleep, 120
            Sendinput, % sw("w", "up")
            Sleep, 350
            s := HUD_Grab(), hand := s ? TM_WhiteHand(s, bench) : ""
            HUD_Free(s)
            if (!hand or Abs(hand.x - c.w / 2) >= HUD_FitW(c) * side)
                continue

            TM_Log("white hand at " hand.x "," hand.y " after " A_Index " steps")
            TM_Click(hand)
            if (TM_WaitGone("", 4000) != "") {
                way := "hand"
                return true
            }

            break
        }

        TM_Picture("no_treadmill")
        way := "middle"  ; closer now, the second time tries everything
    }

    return false
}

; ------------------------------------------------------------
; Getting off
; ------------------------------------------------------------

; Presses Leave ONE time and waits. Leaving too fast can bug the treadmill, and the game may kick for that.
TM_Leave() {
    global TMOn

    Loop, 3
    {
        v := TM_Look()
        if (!v.leave)
            return A_Index > 1 or v.state = ""

        TM_Log("leave")
        TM_Click(v.leave)
        Sleep, 700
        begin := A_TickCount

        Loop {
            if (!TM_Look().leave) {
                TMOn := false
                return true
            }

            Sleep, 200
        } Until (A_TickCount - begin > 2500)
    }

    return false
}

; ------------------------------------------------------------
; Clicks
; ------------------------------------------------------------

; Clicks once and moves the mouse away, a button under the mouse gets another color
TM_Click(b, fast := false) {
    HUD_Click(b.x, b.y, fast)
    Sleep, % fast ? 40 : 80
    c := HUD_Client(HUD_Window())
    HUD_KeepMouse(Round(c.w * 0.2), Round(c.h * 0.75))
}

; Waits until this screen is gone. Returns the new state, or the old one when nothing happened
TM_WaitGone(state, ms := 3000) {
    begin := A_TickCount
    Loop {
        Sleep, 40
        now := TM_Look().state
        if (now != state and now != "")
            return now
    } Until (A_TickCount - begin > ms)
    return now
}
