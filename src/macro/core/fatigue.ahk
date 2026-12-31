; ============================================================
; macro/core/fatigue.ahk
; Stops at the body fatigue you picked, or when it does not go up anymore.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Is the body fatigue at the limit? Can be called all the time, it only looks every 3 s,
; every 0.4 s when it is less than 2 away from the limit, and faster in the last 0.5.
SPFatigueHit(limit) {
    static next := 0, lost := 0, lookAt := 0, good := "", goodAt := 0, odd := 0
    global SPFatigueNow

    If (FatigueStuck)
        Return true
    If (A_TickCount < next)
        Return false

    f := FatigueDigit(HUD_Fatigue(), good)

    If (f = "") {
        ; only the time it really looked counts, not paused, eating or running somewhere else
        If (lost >= 0) and lookAt
            lost += Min(A_TickCount - lookAt, 6000)
        lookAt := A_TickCount

        If (lost > 150000) { ; the popup of an event can cover it for 1.5 minutes
            lost := -1 ; ping once
            TM_Picture("no_fatigue")
            WinGetPos,,, , winH, ahk_exe RobloxPlayerBeta.exe
            Ping("Can not read your body fatigue, so the macro will not stop by itself. " (winH < 750 ? "Make the Roblox window bigger." : "Something may cover it, or turn the camera a bit."))
        }

        next := A_TickCount + 1500
        Return false
    }

    lost := 0, lookAt := 0
    ; it never jumps like that, so a digit was read wrong. The popup of an event stays for up to 5 minutes, so it has to be
    ; there for 6. After a longer time without a number it can be a different one: 2 a minute up, 10 down (asleep)
    If (good != "") and (Abs(f - good) > 3 + (A_TickCount - goodAt) / (f > good ? 30000 : 6000)) {
        odd := odd ? odd : A_TickCount
        If (A_TickCount - odd < 360000) {
            next := A_TickCount + 1500
            Return false
        }
    }

    good := f, goodAt := A_TickCount, odd := 0, SPFatigueNow := f
    LogFatigue(f, limit)

    If (f >= limit) {
        Sleep, 100 ; read it twice before stopping
        f := FatigueDigit(HUD_Fatigue(), good)
        If (f != "") and (f >= limit) and (f - good < 3) {
            SPFatigueNow := f
            Return true
        }
    }

    next := A_TickCount + (f = "" ? 400 : limit - f > 2 ? 3000 : limit - f > 0.5 ? 400 : 100)
    Return FatigueStuck := FatigueStall(good)
}

; The edge of an event popup (Poison, Glory) can cover the first digit: 62.94 was read as 2.94. Puts it back when it fits to
; the last number. Not after a break of a minute (he may have slept), and not for longer than 5 minutes
FatigueDigit(f, good) {
    static looked := 0, since := 0, broke := -30001

    now := A_TickCount, broke := looked and now - looked > 60000 ? now : broke, looked := now
    If (f = "")
        Return ""

    If (good != "" and f < 10 and Abs(f - good) > 3 and now - broke > 30000)
        Loop, 9
            If (Abs(f + A_Index * 10 - good) <= 3) {
                since := since ? since : now
                Return now - since < 300000 ? f + A_Index * 10 : f
            }

    since := 0
    Return f
}

; Did it not go up by FatigueNeed in 5 minutes? Then the 5 minutes start again. SP needs 0.1, because when
; the bag gives nothing (a bug of the game) every run still gives 0.01. Two reads in a row have to agree,
; one wrong digit does not count. A gap (paused with K, eating, not readable) counts as 10 s at most.
; SP: at the bag it never goes down (3 hours of logs), so 0.1 less in 3 reads = pushed away from the bag, gives "fell".
; Auto goes to a bag again by itself, so there 3 minutes are enough (a good bag needed 143 s at most for 0.1)
FatigueStall(f) {
    global AutoWalk
    static low := "", last := "", at := 0, flat := 0, top := "", fell := 0

    now := A_TickCount
    If (f = "reset") {
        last := "", flat := 0, fell := 0
        Return false
    }

    If (last = "") {
        low := f, last := f, at := now, top := f, fell := 0
        Return false
    }

    sp := FatigueNeed > 0.05, gap := now - at > 20000 ; it can go down while he eats or in a pause
    If (gap or top - f > 5) ; more than 5 = a wrong digit for a long time
        top := f, fell := 0
    top := Max(top, Min(f, last)), fell := f <= top - 0.095 ? fell + 1 : 0
    If (sp and fell >= 3)
        Return "fell"

    flat += Min(now - at, 10000), at := now
    If (Min(f, last) > low + FatigueNeed - 0.005)
        low := Min(f, last), flat := 0
    Else If (Max(f, last) < low and (!sp or gap)) ; else one run after it went down would start the time again
        low := Max(f, last)
    last := f
    Return flat >= (sp and AutoWalk ? 180000 : 300000)
}

FatigueText() {
    global SPFatigueNow
    If (FatigueStuck = "fell")
        Return "Your body fatigue goes down, it is " Round(SPFatigueNow, 2) " percent. Somebody may have pushed you away from the bag."
    Return FatigueStuck ? "Body fatigue did not really go up for 5 minutes, it is " Round(SPFatigueNow, 2) " percent." (FatigueNeed > 0.05 ? " The bag may be bugged, try another one." : "") : "Body fatigue is " Round(SPFatigueNow, 2) " percent, that is where you wanted to stop."
}
