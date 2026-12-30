; ============================================================
; macro/trainings/striking-power/punching.ahk
; Punches in combos: 4 M1s, then an M2, with the rhythm bar in between.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Before every round of punching, only with the Rhythm setting. Presses R when the
; rhythm bar is gone or going down (R makes it charge again), not while it charges or is
; full. If no bar is found after 3 presses, R is only pressed once after running, eating
; or drinking, until the bar is seen again.
SPRhythm:
    If (SP2 != "Rhythm")
        Return

    Rhythm := HUD_Rhythm()

    If (!RhythmDue) and (Rhythm = "" or Rhythm < 0 or Rhythm < RhythmPeak - 7) { ; look twice, something can be in front of it
        Sleep, 100
        Rhythm2 := HUD_Rhythm()
        If (Rhythm = "" or Rhythm2 > Rhythm)
            Rhythm := Rhythm2
    }

    If (Rhythm != "" and Rhythm >= 0) {
        RhythmFails := 0, RhythmDue := false
        If (Rhythm >= RhythmPeak - 7) { ; charging or full
            RhythmPeak := Max(RhythmPeak, Rhythm)
            Return
        }

        Notify("Rhythm " Rhythm "%, going down, pressing R")
        Sendinput, % sw("r")
        RhythmPeak := Rhythm
        Return
    }

    RhythmPeak := 0
    If (Rhythm = "") ; small window, the bar can not be seen
        RhythmFails := 3
    If (RhythmFails >= 3) and (!RhythmDue)
        Return

    Notify("Pressing R for rhythm")
    Sendinput, % sw("r")
    RhythmDue := false
    If (++RhythmFails = 3) ; the next look sets it back to 0 when the bar is there
        Notify("Can not see the rhythm bar")
    Sleep, 250 ; then punch, the bar is looked at again after this round
Return

; Ready to punch: shift lock off and the mouse on a spot without buttons
SPReady() {
    global BagX, BagY
    ok := HUD_ShiftLock(false)
    HUD_KeepMouse(BagX, BagY, true)
    Return ok
}

; Punches for ms. Measured in the game: 4 M1s take 0.8 s, after the 4th no M1 works for 1.6 s, also not
; after an M2, and an M2 works about every 4.5 s. So nothing may disturb the 4 M1s, and the M2 and all the
; looking go into the pause. A combo has started when the stamina drops. Stops early when stamina is low
; or Roblox is not in front. Returns true when the body fatigue limit is reached.
SPPunch(ms, limit) {
    global AutoBack, BagX, BagY, SPFatigueNow, SPNoHit
    static again := 0, from := 0 ; start clicking again, and the first M1 can not land before "from"

    old := A_MouseDelay, hit := false
    SetMouseDelay, -1
    start := A_TickCount, combos := 0, seen := 0, first := HUD_Read().stam, stam := first

    Loop {
        While (again - A_TickCount > 0 and again - A_TickCount < 3000)
            Sleep, 10
        HUD_KeepMouse(BagX, BagY) ; puts it back when it was moved
        begin := A_TickCount, began := 0, peak := "", clicks := 0, wait := from - begin
        wait := wait > 0 and wait < 3000 ? wait : 0

        Loop { ; clicks early like a player, so the first M1 lands when the pause ends, then the 4 M1s
            If (!HUD_Front() or AutoBack)
                Break

            HUD_KeepMouse(BagX, BagY)
            Click, Down
            Sleep, 10
            Click, Up
            Sleep, 20
            now := A_TickCount

            If (!began and Mod(++clicks, 2) = 0) {
                s := HUD_Read().stam
                If (s != "" and (peak = "" or s > peak or now - begin < wait)) ; before that it is only the M2
                    peak := s
                Else If (s != "" and s <= peak - 0.25)
                    began := now, seen++
            }
        } Until (began ? now - began >= 900 : now - begin >= wait + 1500) ; could not see it
        If (!HUD_Front() or AutoBack) ; closed or another window in front: no more clicks
            Break

        combos++, ended := A_TickCount
        again := began ? began + 1650 : ended + 800, from := began ? began + 2150 : 0
        Sleep, 250
        HUD_KeepMouse(BagX, BagY, true)

        Loop { ; it does not work right after the 4th M1, so keep trying
            If (!HUD_Front() or AutoBack)
                Break

            Click, Right, Down
            Sleep, 10
            Click, Right, Up
            Sleep, 30
        } Until (A_TickCount - ended >= 750)
        If (SPFatigueHit(limit)) {
            hit := true
            Break
        }

        stam := HUD_Read().stam
        If (stam != "" and stam <= 12) or (!WinActive("ahk_exe RobloxPlayerBeta.exe"))
            Break
    } Until (A_TickCount - start >= ms)
    SetMouseDelay, %old%
    SPLog(combos, seen, A_TickCount - start, first, stam)
    SPNoHit := combos >= 2 and !seen and first != "" and stam != "" and stam >= first + 15 ? SPNoHit + 1 : 0 ; it only went up: no punch landed
    Return hit
}

; A whole round without one punch: something is in the way, like an open menu, or the mouse or the style is wrong
SPMissed:
    Notify("The punches do not land, trying again")
    If (AutoWalk) {
        Func("AU_Log").Call("no punch landed" ", picture: " LogShot())
        Func("HUD_CloseMenu").Call()
    }

    HUD_KnownOff(false) ; look at shift lock again
    SPReady()
    RhythmDue := true

    If (SPNoHit >= 3) {
        SPNoHit := 0
        If (AutoWalk) {
            Gosub, % "AutoToBag"
        } Else
            Ping("The punches do not land. Check if you stand at the bag.")
    }
Return

SPLog(combos, seen, ms, first, stam) {
    global DevMode, SPFatigueNow
    If (DevMode = 1)
        FileAppend, % A_Hour ":" A_Min ":" A_Sec " " combos " combos (" seen " seen) in " ms " ms, stamina " Round(first, 1) " to " Round(stam, 1) ", fatigue " Round(SPFatigueNow, 2) "`n", %LogDir%\striking-power.txt
}
