; ============================================================
; macro/trainings/durability/round.ahk
; One round: starts it and stops at the HP.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Starts the training and stops it in time. The click is on the floor, not on the pad, so
; it can not buy again, and the mouse stays there so stopping is instant.
DuraTrain(stopAt, fatigue) {
    global DuraOn

    c := HUD_Client(HUD_Window()), x := Round(c.w * 0.125), y := Round(c.h * 0.8)
    last := HUD_Read().hp, hit := 0, down := false, lost := 0
    DuraOn := true
    HUD_Click(x, y)
    begin := A_TickCount, fell := begin

    Loop {
        Sleep, 30
        HUD_KeepMouse(x, y)
        hp := HUD_Read().hp, now := A_TickCount

        If (hp = "") {
            If (!lost)
                lost := now
            If (now - lost > 1000) ; blind is dangerous
                Return DuraStop() ? "can not see HP" : "could not stop"

            Continue
        }

        lost := 0

        If (hp <= stopAt + 5 or (last != "" and hp < last - 5)) { ; look twice, one wrong read must not stop it
            again := HUD_Read().hp
            If (again = "")
                Continue

            hp := Max(hp, again)
        }

        If (last != "" and hp < last - 0.5)
            hit := Max(hit, last - hp), fell := now, down := true
        last := hp
        If (hp <= stopAt)
            Return DuraStop() ? "HP " Round(hp) "%" : "could not stop"
        If (hp <= hit) ; one more hit like the biggest one would kill
            Return DuraStop() ? "HP " Round(hp) "%, hits of " Round(hit) "%" : "could not stop"
        If (!down and now - begin > 7000) {
            DuraOn := false
            Return "did not start"
        }

        If (down and now - fell > 8000) {
            DuraOn := false
            Return "it ended"
        }

        If (hp > stopAt + 25 and SPFatigueHit(fatigue))
            Return DuraStop() ? "body fatigue" : "could not stop"
    }
}

; Clicks once to stop and looks if HP stays the same. Clicks again only when it still goes down.
DuraStop() {
    global DuraOn

    c := HUD_Client(HUD_Window())

    Loop, 4
    {
        HUD_Click(Round(c.w * 0.125), Round(c.h * 0.8))
        Sleep, 400
        from := HUD_Read().hp, begin := A_TickCount, falls := false

        Loop {
            Sleep, 50
            hp := HUD_Read().hp
            If (from = "")
                from := hp
            If (hp != "" and hp < from - 1) {
                falls := true
                Break
            }
        } Until (A_TickCount - begin > 1800)
        If (!falls) {
            DuraOn := false
            Return true
        }
    }

    DuraOn := false
    Return false
}
