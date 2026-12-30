; ============================================================
; cook/cooking/stock.ahk
; Looks in the bag and says what can be cooked with it.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Opens the bag, reads it and closes it again. "" = that did not work
CookPeek() {
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    WinWaitActive, ahk_exe RobloxPlayerBeta.exe,, 2
    Sleep, 200
    If (!HUD_Front() or !HUD_ShiftLock(false) or !INV_Open())
        Return ""

    v := ""
    Loop, 3
    {
        If (IsObject(v := CookLook(true, true)))
            Break
        Sleep, 200
    }
    INV_Toggle()
    Return v
}

; Reads the number of every ingredient while the picture is still there
CookCount(s, v) {
    For i, list in [v.slots, v.tiles]
        For _, box in list
            If (box.item and (box.name := CookName(box.sig)) != "")
                box.count := INV_Number(s, box, i = 1)
}

; How many of every ingredient. A number that can not be read is 2 or more, then "Egg?" is set too
CookStock(v) {
    have := {}
    For _, list in [v.slots, v.tiles]
        For _, box in list {
            name := box.name
            If (name = "")
                Continue
            have[name] := (have[name] ? have[name] : 0) + (box.count = "" ? 2 : box.count)
            If (box.count = "")
                have[name "?"] := true
        }
    Return have
}

; What is missing for a recipe, "" = nothing
CookLacks(r, have) {
    text := ""
    For _, need in r.needs {
        got := have[need[1]] ? have[need[1]] : 0
        If (got < need[2])
            text .= (text = "" ? "" : ", ") (got ? "1 more " : need[2] > 1 ? need[2] " " : "") need[1]
    }
    Return text
}

; How often a recipe can be cooked, "" = a number could not be read
CookTimes(r, have) {
    times := ""
    For _, need in r.needs {
        If (have[need[1] "?"])
            Return ""
        n := (have[need[1]] ? have[need[1]] : 0) // need[2]
        times := times = "" ? n : Min(times, n)
    }
    Return times
}
