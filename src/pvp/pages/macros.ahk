; ============================================================
; pvp/pages/macros.ahk
; The page with all PvP macros.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The page
; ------------------------------------------------------------

BuildMacros:
    ; Macros
    For i, m in Macros {
        x := Mod(i, 2) ? 79 : 366, y := 54 + (i - 1) // 2 * 42

        ; the text is not part of the checkbox: Windows draws a dotted box around it after a click
        Gui, Add, Checkbox, % "x" x " y" y " w14 h16 vBox" i " gBoxClick Checked" m.on

        ; name and description end 15 before the key list, 31 letters fit, a longer one gets ... (0x4000)
        Gui, Add, Text, % "x" x + 18 " y" y + 1 " w" Min(StrLen(m.name) * 6 + 2, 186) " h16 +0x4000 vName" i " gNameClick", % m.name
        Gui, Font, c808080
        Gui, Add, Text, % "x" x + 18 " y" y + 17 " w186 h16 +0x4000 vAbout" i, % m.about
        Gui, Font, cBlack
        Gui, Add, DDL, % "x" x + 219 " y" y - 1 " w54 -Tabstop vKey" i " gKeyPick", % "F1|F2|F3|F4|F5|F6|F7|F8" (Macros.Length() > 8 ? "|None" : "") ; None only when there are more macros than keys
        GuiControl, ChooseString, Key%i%, % m.key
        For _, c in ["Box", "Name", "About", "Key"]
            Pages.Macros.Push(c i)
    }

    ; the scrollbar: thin, wheel or drag
    If (Macros.Length() > 8) {
        Gui, Add, Text, x640 y44 w12 h172 vBarClick gBarDrag +BackgroundTrans

        ; three pieces below each other, PlaceRows gives them their size. Nothing overlaps, or the light one hides the dark one
        Gui, Add, Progress, x644 y46 w4 h1 -E0x20000 cDCDCDC BackgroundDCDCDC vBarAbove, 100
        Gui, Add, Progress, x644 y47 w4 h1 -E0x20000 c909090 Background909090 vBarThumb, 100
        Gui, Add, Progress, x644 y48 w4 h1 -E0x20000 cDCDCDC BackgroundDCDCDC vBarBelow, 100
        Pages.Macros.Push("BarClick", "BarAbove", "BarThumb", "BarBelow")
        OnMessage(0x20A, "Wheel")
    }
Return

TabMacros:
    ShowPage("Macros")
Return

BoxClick:
    i := RegExReplace(A_GuiControl, "\D")
    GuiControlGet, got, 1:, Box%i%
    SetMacro(i, got)
Return

NameClick:
    i := RegExReplace(A_GuiControl, "\D")
    SetMacro(i, !Macros[i].on)
Return

; ------------------------------------------------------------
; Scrolling
; ------------------------------------------------------------

; Puts the 4 rows from TopRow on into the box and hides the others
PlaceRows() {
    global MainHwnd
    static down := {Box: 0, Name: 1, About: 17, Key: -1}
    held := HoldDraw()

    For i, m in Macros {
        r := (i - 1) // 2 - TopRow
        For c, dy in down {
            GuiControl, 1:Move, %c%%i%, % "y" 54 + r * 42 + dy
            GuiControl, % r >= 0 and r < 4 ? "1:Show" : "1:Hide", %c%%i%
        }
    }

    all := Ceil(Macros.Length() / 2), above := 168 * TopRow // all, thumb := 168 * 4 // all
    GuiControl, 1:Move, BarAbove, % "y46 h" above
    GuiControl, 1:Move, BarThumb, % "y" 46 + above " h" thumb
    GuiControl, 1:Move, BarBelow, % "y" 46 + above + thumb " h" 168 - above - thumb
    If (held)
        DrawNow()
}

ScrollTo(row) {
    row := Max(0, Min(Ceil(Macros.Length() / 2) - 4, row))
    If (row != TopRow)
        TopRow := row, PlaceRows()
}

Wheel(wParam) {
    If (A_Gui != 1)
        Return
    If (Page = "Macros")
        ScrollTo(TopRow + ((wParam >> 16 & 0xFFFF) > 0x7FFF ? 1 : -1))
    Return 0 ; or it changes a key
}

BarDrag:
    CoordMode, Mouse, Client
    While GetKeyState("LButton", "P") {
        MouseGetPos,, my
        ScrollTo(Round((my - 46) / 168 * Ceil(Macros.Length() / 2) - 2)) ; the middle of the bar goes to the mouse
        Sleep, 15
    }
Return
