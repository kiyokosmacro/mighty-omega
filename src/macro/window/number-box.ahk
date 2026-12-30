; ============================================================
; macro/window/number-box.ahk
; The number boxes for the body fatigue, always from 0 to 99.99.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The box
; ------------------------------------------------------------

; Number box of the SP, Strike Speed and Durability tabs, always under 100
SPFatigueBox:
    FatigueOf := {d4: "d4", SS4: "SS4", T8: "T8", W6: "W6", mu8: "mu8"}[A_GuiControl]
    If (!FatigueOf)
        FatigueOf := "SP6"
    CleanNumber(FatigueOf, {d4: DuraFatigueHwnd, SS4: SSFatigueHwnd, T8: TreadFatigueHwnd, W6: WeightFatigueHwnd, mu8: MuscleFatigueHwnd, SP6: SPFatigueHwnd}[FatigueOf])
Return

; What the number box means: 1399 = 13.99, empty = 65. No commas, the settings are saved with them.
FatigueValue(x) {
    x := RTrim(StrReplace(OneSeparator(x), ",", "."), ".")
    Return x >= 100 ? "99" : x > 0 ? RegExReplace(x, "(\.\d\d)\d+$", "$1") : "65"
}

; Arrows: one up or down, and 18.30 becomes 19.30
SPFatigueArrow:
    ArrowOf := A_GuiControl = "d19" ? "d19" : A_GuiControl = "SS19" ? "SS19" : A_GuiControl = "T19" ? "T19" : A_GuiControl = "W15" ? "W15" : A_GuiControl = "mu19" ? "mu19" : "SP19"
    FatigueOf := {SP19: "SP6", SS19: "SS4", d19: "d4", T19: "T8", W15: "W6", mu19: "mu8"}[ArrowOf]
    GuiControlGet, ArrowPos,, %ArrowOf%
    ArrowPos := StrReplace(ArrowPos, ",") - 5000
    If (ArrowPos = 0)
        Return

    GuiControl,, %ArrowOf%, 5000
    GuiControlGet, FatigueBox,, %FatigueOf%
    FatigueBox := RTrim(StrReplace(OneSeparator(FatigueBox), ",", "."), ".")
    If FatigueBox is not number
        FatigueBox := 65
    If (FatigueBox + ArrowPos >= 100)
        Return

    FatigueBox := Max(1, FatigueBox + ArrowPos)
    GuiControl,, %FatigueOf%, % FatigueBox = Round(FatigueBox) ? Round(FatigueBox) : Round(FatigueBox, 2)
Return

; ------------------------------------------------------------
; Typing
; ------------------------------------------------------------

; Number box: 2 digits, one . or , and 2 digits, so 0 to 99.99. A dot is added after the
; second digit when there is none, and what does not fit is not typed in. The dot can be deleted:
; 1399 then counts as 13.99.
CleanNumber(ctrl, hwnd) {
    global NumberSteps

    steps := NumberSteps[ctrl]
    If (!steps) ; the settings are still loading
        Return

    GuiControlGet, old,, %ctrl%
    If ("x" old == "x" steps.list[steps.at])
        Return

    gone := StrLen(old) < StrLen(steps.list[steps.at]) and RegExMatch(old, "^\d{0,4}$") ; deleting: the dot may go too
    new := gone ? old : OneSeparator(old)
    If (!gone) and (new != "") and (!RegExMatch(new, "^\d{0,2}([.,]\d{0,2})?$"))
        new := steps.list[steps.at], back := true

    If !("x" new == "x" steps.list[steps.at]) { ; the x keeps 13. and 13 apart ; remember it for Ctrl+Z, what was undone before is gone now
        While (steps.list.Length() > steps.at)
            steps.list.Pop()
        steps.list.Push(new ""), steps.at++
    }

    If ("x" new == "x" old)
        Return

    VarSetCapacity(caret, 4, 0)
    SendMessage, 0xB0, &caret, 0,, ahk_id %hwnd%
    caret := NumGet(caret, 0, "UInt")
    caret := back ? caret - 1 : StrLen(OneSeparator(SubStr(old, 1, caret)))
    GuiControl,, %ctrl%, %new%
    SendMessage, 0xB1, caret, caret,, ahk_id %hwnd% ; keep typing at the same place
}

; Every key typed in a number box comes here first, so a wrong one never shows up.
; Also Ctrl+Z and Ctrl+Y (or Ctrl+Shift+Z), the undo of Windows is lost when the text is corrected.
; CleanNumber still checks afterwards, for example when something is pasted.
NumberKey(char, lParam, msg, box) {
    global NumberBoxes, NumberSteps

    Critical
    for ctrl, hwnd in NumberBoxes
        If (hwnd = box)
            break
    If (!hwnd or hwnd != box)
        Return PlanKey(char, box)

    If (char = 26 or char = 25) {
        steps := NumberSteps[ctrl], to := steps.at + ((char = 25 or GetKeyState("Shift")) ? 1 : -1)
        If (to >= 1 and to <= steps.list.Length()) {
            steps.at := to, text := steps.list[to]
            SetNumber(ctrl, hwnd, text, StrLen(text))
        }

        Return 0
    }

    If (char < 32) ; backspace, copy, paste and so on
        Return
    If (!InStr("0123456789.,", Chr(char)))
        Return 0

    GuiControlGet, old,, %ctrl%
    VarSetCapacity(from, 4, 0), VarSetCapacity(till, 4, 0)
    SendMessage, 0xB0, &from, &till,, ahk_id %hwnd%
    from := NumGet(from, 0, "UInt"), till := NumGet(till, 0, "UInt")
    left := SubStr(old, 1, from) Chr(char), typed := left SubStr(old, till + 1)
    new := OneSeparator(typed)
    If (!RegExMatch(new, "^\d{0,2}([.,]\d{0,2})?$"))
        Return 0
    If ("x" new == "x" typed)
        Return

    SetNumber(ctrl, hwnd, new, StrLen(OneSeparator(left)))
    Return 0
}

SetNumber(ctrl, hwnd, text, caret) {
    SendMessage, 0xB, 0, 0,, ahk_id %hwnd% ; draw it once, when it is done
    GuiControl,, %ctrl%, %text%
    SendMessage, 0xB1, caret, caret,, ahk_id %hwnd%
    SendMessage, 0xB, 1, 0,, ahk_id %hwnd%
    DllCall("InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 1)
}

OneSeparator(x) {
    x := RegExReplace(x, "[^\d.,]")
    If (i := RegExMatch(x, "[.,]"))
        Return SubStr(x, 1, i) RegExReplace(SubStr(x, i + 1), "[.,]")
    Return StrLen(x) > 2 ? SubStr(x, 1, 2) "." SubStr(x, 3) : x
}
