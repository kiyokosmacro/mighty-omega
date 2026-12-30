; ============================================================
; macro/trainings/shared/stamina.ahk
; Waits for stamina and stops at the body fatigue.
; Treadmill, weight, push ups and running use this together. Change something here = test all four.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Waits until the stamina is back, or until it stops going up for 20 seconds
RestStamina:
    Notify("Low stamina, resting")
    StamBest := 0, StamAt := A_TickCount
    Loop {
        Sleep, 300
        stam := HUD_Read().stam
        If (stam != "") and (stam > StamBest + 0.5)
            StamBest := stam, StamAt := A_TickCount
    } Until (stam != "" and stam >= 95) or (A_TickCount - StamAt > 20000)
Return

TMFatigueStop:
    If (View.state != "stat" and View.state != "level") ; in the menu he stays on, nobody can hit him there
        TM_Leave()
    StopMacro(FatigueText(), T12)
Return
