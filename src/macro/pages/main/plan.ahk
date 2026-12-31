; ============================================================
; macro/pages/main/plan.ahk
; The plan for the Auto tab: which trainings, how many sessions of each, and if it starts again after the last one.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The page
; ------------------------------------------------------------

; 5 lines can be seen, the others are reached with the wheel or the bar. The lines themselves are in PlanRows, PlanTop = lines above the first one
BuildPlan:
    PlanGrips := {}, PlanBoxes := {}
    Gui, Add, Text, x80 y50 vpl1, Everything in one bracket is one session.

    Loop, 5
    {
        PlanY := 46 + A_Index * 28
        Gui, Add, Text, % "x78 y" PlanY " w14 h20 +0x200 Center gPlanMove HwndPlanGrip vpl" A_Index + 34, % Chr(0x2261) ; hold it to move the line
        PlanGrips[PlanGrip] := true
        Gui, Add, Text, % "x94 y" PlanY + 4 " w22 vpl" A_Index + 1
        Gui, Add, DDL, % "x118 y" PlanY " w130 gPlanPick vpl" A_Index + 6, % PLAN_Names()
        Gui, Add, Edit, % "x254 y" PlanY " w38 h21 Center Limit5 gPlanPick HwndPlanBox vpl" A_Index + 11
        PlanBoxes[PlanBox] := "pl" A_Index + 11
        Gui, Add, Text, % "x296 y" PlanY + 4 " w10 vpl" A_Index + 16, `%
        Gui, Add, Picture, % "w9 h9 x438 y" PlanY + 6 " gPlanRemove vpl" A_Index + 21, assets\icons\buttons\close.png

        ; a bracket: how often, its name, its body fatigue and three lines. PlanBrackets puts them where they belong
        Gui, Add, Edit, % "x400 y" PlanY " w26 h21 Center Number Limit2 gPlanPick HwndPlanBox vpl" A_Index + 43
        PlanBoxes[PlanBox] := "pl" A_Index + 43
        Gui, Add, Text, % "x390 y" PlanY + 4 " w8 vpl" A_Index + 48, x
        Gui, Add, Text, % "x324 y" PlanY - 3 " w62 h13 vpl" A_Index + 53
        Gui, Font, c646464
        Gui, Add, Text, % "x324 y" PlanY + 10 " w62 h13 vpl" A_Index + 58
        Gui, Font, cBlack
        Gui, Add, Progress, % "x312 y" PlanY " w8 h2 -E0x20000 c0A58B8 Background0A58B8 HwndPlanLine vpl" A_Index + 63, 100
        PlanNoEdge(PlanLine)
        Gui, Add, Progress, % "x318 y" PlanY " w2 h16 Vertical -E0x20000 c0A58B8 Background0A58B8 HwndPlanLine vpl" A_Index + 68, 100
        PlanNoEdge(PlanLine)
        Gui, Add, Progress, % "x312 y" PlanY " w8 h2 -E0x20000 c0A58B8 Background0A58B8 HwndPlanLine vpl" A_Index + 73, 100
        PlanNoEdge(PlanLine)
    }

    Gui, Font, underline c0A58B8
    Gui, Add, Text, x118 y80 vpl27 gPlanAdd HwndPlanAddHwnd, + Add training
    Gui, Font, norm cBlack
    ; the text is not part of the checkbox: Windows draws a dotted box around it after a click
    Gui, Add, Checkbox, x80 y254 w14 h16 vpl28 gPlanLeave
    Gui, Add, Text, x98 y255 w40 h16 vpl43 gPlanLoopText, Loop
    Gui, Add, Text, x254 y234 vpl41, Leave Settings
    Gui, Add, DDL, x254 y251 w94 vpl42, Exit Roblox|Shutdown|Do Nothing
    Gui, Add, Button, w100 h23 x356 y250 vpl29 gPlanSave, Save
    Gui, Add, Picture, w9 h9 x459 y44 vpl30 gTabAuto, assets\icons\buttons\close.png

    ; the scrollbar: three pieces below each other, PlanShow gives them their size
    Gui, Add, Text, x450 y72 w14 h138 vpl31 gPlanDrag +BackgroundTrans
    Gui, Add, Progress, x455 y74 w4 h1 -E0x20000 cDCDCDC BackgroundDCDCDC vpl32, 100
    Gui, Add, Progress, x455 y75 w4 h1 -E0x20000 c909090 Background909090 vpl33, 100
    Gui, Add, Progress, x455 y76 w4 h1 -E0x20000 cDCDCDC BackgroundDCDCDC vpl34, 100
    Gui, Add, Progress, x78 y74 w350 h22 -E0x20000 cCFE2F3 BackgroundCFE2F3 vpl40, 100 ; where the line that is held will land
    OnMessage(0x20A, "PlanWheel")
Return

PagePlan:
    OpenTab := "PL", PlanNow := PLAN_Load(), PlanTop := 0, PlanGap := 0
    PlanRows := IsObject(PlanNow) ? PlanNow.lines : [{name: "Striking Power", count: 1, add: 65}]
    PlanFresh()
    HoldDraw()
    GuiControl,, title, % Chr(0x1F501) " My plan"
    HideOthers("Plan")
    ShowTab("Plan")
    GuiControl,, pl28, % IsObject(PlanNow) ? PlanNow.loop : 1
    GuiControl, ChooseString, pl42, % IsObject(PlanNow) ? PlanNow.leave : "Do Nothing"
    Gosub, PlanLeave
    PlanShow(true)
    DrawNow()
Return

PlanLoopText:
    GuiControlGet, PlanLoop,, pl28
    GuiControl,, pl28, % !PlanLoop

; With Loop it never ends, so there is nothing to leave
PlanLeave:
    GuiControlGet, PlanLoop,, pl28
    GuiControl, % PlanLoop ? "Hide" : "Show", pl41
    GuiControl, % PlanLoop ? "Hide" : "Show", pl42
    PlanEnds()
Return

; Puts the lines from PlanTop on into the 5 places. Only what is different gets touched: drawing the whole page again flashed while scrolling
PlanShow(fresh := false) {
    global PlanRows, PlanTop, PlanFilling, PlanGap
    static was := {}
    before := A_IsCritical
    Critical ; the next step of the wheel waits, or two of them mix up the lines
    if (fresh)
        was := {}

    PlanFilling := true, all := PlanRows.Length(), PlanTop := Max(0, Min(all - 5, PlanTop))

    Loop, 5
    {
        row := PlanRows[PlanTop + A_Index], i := A_Index
        if (row) {
            if (was["no" i] != PlanTop + i)
                GuiControl,, % "pl" i + 1, % (was["no" i] := PlanTop + i) "."
            GuiControlGet, now,, % "pl" i + 6
            if (now != row.name)
                GuiControl, ChooseString, % "pl" i + 6, % row.name
            GuiControlGet, now,, % "pl" i + 11
            if ("x" now != "x" row.text)
                GuiControl,, % "pl" i + 11, % row.text
        }

        show := row and PlanTop + i != PlanGap ? "Show" : "Hide" ; the line that is held is on the card at the mouse
        if (was["row" i] != show) {
            was["row" i] := show
            for _, n in [1, 6, 11, 16, 21, 34]
                PlanPlace("pl" i + n, "", show)
        }
    }

    gap := PlanGap ? PlanGap - PlanTop : 0
    if (was.gap != gap) {
        was.gap := gap
        if (gap)
            PlanPlace("pl40", 46 + gap * 28)
        PlanPlace("pl40", "", gap ? "Show" : "Hide")
    }

    PlanBrackets(fresh)

    if (was.link != Min(5, all)) ; the link is below the last line
        was.link := Min(5, all), PlanPlace("pl27", 80 + 28 * was.link)
    PlanDraw()

    if (was.bar != (all > 5 ? "Show" : "Hide")) {
        was.bar := all > 5 ? "Show" : "Hide"
        for _, n in [31, 32, 33, 34]
            GuiControl, % was.bar, pl%n%
    }

    if (all > 5 and was.at != PlanTop "/" all) {
        was.at := PlanTop "/" all, above := 134 * PlanTop // all, thumb := 134 * 5 // all
        GuiControl, Move, pl32, % "y74 h" above
        GuiControl, Move, pl33, % "y" 74 + above " h" thumb
        GuiControl, Move, pl34, % "y" 74 + above + thumb " h" 134 - above - thumb
    }

    PlanFilling := false
    Critical, % before ? before : "Off" ; or it stays on for everything after this
}

; Windows gives every bar a grey edge, on a thin line that is all you see
PlanNoEdge(bar) {
    WinSet, ExStyle, -0x20000, ahk_id %bar%
    DllCall("SetWindowPos", "Ptr", bar, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x37)
}

; The brackets that can be seen. One that goes on above or below has no end there. PlanSlots = which one is in which place
PlanBrackets(fresh := false) {
    global PlanRows, PlanTop, PlanGap, PlanSlots
    static was := {}
    if (fresh)
        was := {}

    PlanSlots := []
    if (!PlanGap) ; not while a line is moved
        for n, g in PLAN_Groups(PlanRows)
            if (g.to > PlanTop and g.from <= PlanTop + 5)
                g.no := n, PlanSlots.Push(g)

    Loop, 5
    {
        g := PlanSlots[A_Index], i := A_Index
        top := g ? Max(1, g.from - PlanTop) : 0, end := g ? Min(5, g.to - PlanTop) : 0
        opens := g and g.from > PlanTop, closes := g and g.to <= PlanTop + 5

        if (g and was["place" i] != top "/" end) {
            was["place" i] := top "/" end, mid := 56 + 14 * (top + end)
            PlanPlace("pl" i + 43, mid - 10), PlanPlace("pl" i + 48, mid - 6)
            PlanPlace("pl" i + 53, mid - 13), PlanPlace("pl" i + 58, mid)
            PlanPlace("pl" i + 63, 49 + 28 * top), PlanPlace("pl" i + 73, 63 + 28 * end)
            PlanPlace("pl" i + 68, 49 + 28 * top, "", 16 + 28 * (end - top))
        }

        if (g) {
            PlanText("pl" i + 43, PlanRows[g.from].often), PlanText("pl" i + 53, "Session " g.no)
        }

        for n, show in {43: g, 48: g, 53: g, 58: g, 63: opens, 68: g, 73: closes} {
            show := show ? "Show" : "Hide"
            if (was[n "s" i] != show)
                PlanPlace("pl" i + n, "", was[n "s" i] := show)
        }
    }
    PlanEnds()
}

; How the brackets end. The last one can be less than 65: with Loop something is missing, without it the plan stops there and there is no bed
PlanEnds() {
    global PlanSlots
    GuiControlGet, loop,, pl28
    for i, g in PlanSlots
        PlanText("pl" i + 58, g.sum > 64.99 ? "65 %, bed" : loop ? PLAN_Num(65 - g.sum) " % left" : PLAN_Num(g.sum) "% end")
}

; Only when it is different, or it flashes
PlanText(ctrl, text) {
    GuiControlGet, now,, %ctrl%
    if ("x" now != "x" text)
        GuiControl,, %ctrl%, %text%
}

; Moves, shows or hides something without drawing it. PlanDraw draws all of it at once, piece by piece it flashed (owner)
PlanPlace(ctrl, y := "", show := "", h := "") {
    global PlanChanged
    GuiControlGet, hwnd, Hwnd, %ctrl%
    GuiControlGet, at, Pos, %ctrl%
    PlanChanged := IsObject(PlanChanged) ? PlanChanged : []
    y := y = "" ? atY : y, h := h = "" ? atH : h
    PlanChanged.Push([atX, atY, atX + atW, atY + atH], [atX, y, atX + atW, y + h])

    ; 0x1C = no drawing, 0x40 = show, 0x80 = hide
    DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", 0, "Int", atX, "Int", y, "Int", atW, "Int", h, "UInt", 0x1C | (show = "Show" ? 0x40 : show = "Hide" ? 0x80 : 0))
}

PlanDraw() {
    global PlanChanged, MainHwnd
    if (!IsObject(PlanChanged))
        return

    all := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", 0, "Int", 0, "Ptr")
    for _, r in PlanChanged {
        one := DllCall("CreateRectRgn", "Int", r[1], "Int", r[2], "Int", r[3], "Int", r[4], "Ptr")
        DllCall("CombineRgn", "Ptr", all, "Ptr", all, "Ptr", one, "Int", 2), DllCall("DeleteObject", "Ptr", one)
    }
    PlanChanged := ""
    if (DllCall("IsWindowVisible", "Ptr", MainHwnd)) {
        DllCall("dwmapi\DwmFlush") ; the screen just showed a picture, so this is done before the next one
        DllCall("RedrawWindow", "Ptr", MainHwnd, "Ptr", 0, "Ptr", all, "UInt", 0x185)
    }
    DllCall("DeleteObject", "Ptr", all)
}

; ------------------------------------------------------------
; Changing it
; ------------------------------------------------------------

; Another training or number in one of the places. Critical: two of these at the same time mixed up the lines
PlanPick:
    Critical
    If (SubStr(A_GuiControl, 3) > 11) ; a number
        PlanNoZero(A_GuiControl)
    PlanRead()
Return

; Every key typed in a number box comes here first (from NumberKey), so what is wrong never shows up: 1 to 99 sessions, 1 to 65 %.
; 0 = the key does nothing
PlanKey(char, box) {
    global PlanBoxes
    if (!PlanBoxes.HasKey(box))
        return
    if (char = 26 or char = 25)
        return PlanUndo(box, char = 25 or GetKeyState("Shift"))
    if (char < 32 and char != 8)  ; copy, paste and so on
        return

    ctrl := PlanBoxes[box], much := SubStr(ctrl, 3) < 17
    GuiControlGet, old,, %ctrl%
    VarSetCapacity(from, 4, 0), VarSetCapacity(till, 4, 0)
    SendMessage, 0xB0, &from, &till,, ahk_id %box%
    from := NumGet(from, 0, "UInt"), till := NumGet(till, 0, "UInt")

    if (char != 8) {
        left := SubStr(old, 1, from) Chr(char), typed := left SubStr(old, till + 1)
        if (!much)
            return RegExMatch(typed, "^[1-9]\d?$") ? "" : 0
        if (!InStr("0123456789.,", Chr(char)))
            return 0
        new := StrReplace(OneSeparator(typed), ",", ".")
        if (!RegExMatch(new, "^[1-9]\d?(\.\d{0,2})?$"))
            return 0
        if ("x" new = "x" typed)
            return
        SetNumber(ctrl, box, new, StrLen(OneSeparator(left)))
        return 0
    }

    new := SubStr(old, 1, from = till ? Max(0, from - 1) : from) SubStr(old, till + 1)
    if (new = "" or RegExMatch(new, "^[1-9]"))
        return
    new := LTrim(new, "0")  ; the 1 of 10 was deleted
    SetNumber(ctrl, box, SubStr(new, 1, 1) = "." ? "" : new, 0)
    return 0
}

; Ctrl+Z and Ctrl+Y (or Ctrl+Shift+Z). The steps belong to the line and not to the box, the boxes show other lines after scrolling
PlanUndo(box, forward) {
    global PlanBoxes, PlanRows, PlanTop, PlanSlots
    Critical
    PlanRead()  ; the last key may not be in the steps yet
    ctrl := PlanBoxes[box], n := SubStr(ctrl, 3), much := n < 17
    i := much ? PlanTop + n - 11 : PlanSlots[n - 43].from, row := PlanRows[i]
    steps := much ? row.steps : row.times, to := steps.at + (forward ? 1 : -1)
    if (to >= 1 and to <= steps.list.Length()) {
        steps.at := to, text := steps.list[to]
        if (much)
            PlanTyped(i, text)
        else
            PlanOften(i, text)
        SetNumber(ctrl, box, text, StrLen(text)), PlanShow()
    }
    return 0
}

; Remembers a new number for Ctrl+Z, what was undone before is gone then. Gives the steps
PlanStep(steps, was, now) {
    if (!steps)
        steps := {list: [was ""], at: 1}
    if ("x" now = "x" steps.list[steps.at])
        return steps
    while (steps.list.Length() > steps.at)
        steps.list.Pop()
    steps.list.Push(now ""), steps.at++
    return steps
}

; The backup, for example when something is pasted
PlanNoZero(box) {
    GuiControlGet, now,, %box%
    if (SubStr(box, 3) > 16)
        good := RegExReplace(now, "\D|^0+")
    else if (RegExMatch(now, "^([1-9]\d{0,3}|[1-9]\d?\.\d{0,2}|0\.\d{1,2})?$")) ; 325 = the dot was deleted, 0.8 = what is left in a bracket
        return
    else
        RegExMatch(StrReplace(OneSeparator(now), ",", "."), "^[1-9]\d?(\.\d{0,2})?", good)
    if ("x" good != "x" now)
        GuiControl,, %box%, %good%
}

; Left a number box: an empty one gets its number back. Not while typing, or 3 could not be changed to 5
PlanFill:
    Critical
    If (OpenTab != "PL" or PlanGap)
        Return
    PlanRead(), PlanFresh(), PlanShow()
Return

; What the boxes show is what counts again, and the next number typed starts from here
PlanFresh() {
    global PlanRows, PlanBase
    PlanBase := "", PlanRest()
    for _, row in PlanRows
        row.text := PLAN_Num(row.add), row.count := PLAN_Clean(row.count), row.often := row.count
}

; Without Loop: more was typed in the last line than fits before the bed, so the rest is a line of its own after it
PlanRest() {
    global PlanRows
    GuiControlGet, loop,, pl28
    row := PlanRows[PlanRows.Length()], rest := row.rest
    for _, one in PlanRows
        one.rest := ""
    if (!rest or loop or PlanRows.Length() >= 99)
        return
    row.steps := PlanStep(row.steps, row.text, PLAN_Num(row.add))
    PlanRows.Push({name: row.name, count: row.count, add: rest})
}

; Takes over what was changed in the 5 places. Only one box can be different, the others follow in PlanShow
PlanRead() {
    global PlanRows, PlanTop, PlanFilling, PlanSlots, PlanGap
    if (PlanFilling or PlanGap)
        return

    Loop, 5
    {
        if (!(row := PlanRows[PlanTop + A_Index]))
            break
        GuiControlGet, name,, % "pl" A_Index + 6
        if (name != "")
            row.name := name
    }

    Loop, 5
    {
        if (!(row := PlanRows[PlanTop + A_Index]))
            break
        GuiControlGet, text,, % "pl" A_Index + 11
        if ("x" text != "x" row.text) {
            PlanTyped(PlanTop + A_Index, text), PlanShow()
            return
        }
    }

    for i, g in PlanSlots {
        GuiControlGet, text,, % "pl" i + 43
        if ("x" text != "x" PlanRows[g.from].often) {
            PlanOften(g.from, text), PlanShow()
            return
        }
    }
}

; A new % for line i. While typing it always starts from how it was before (PlanBase), or 3 on the way to 32 would already mix up the others
PlanTyped(i, text) {
    global PlanRows, PlanBase
    GuiControlGet, loop,, pl28
    if (PlanBase.line != i) {
        PlanBase := {line: i, rows: []}
        for _, row in PlanRows
            PlanBase.rows.Push({add: row.add, count: row.count})
    }
    for n, row in PlanRows
        row.add := PlanBase.rows[n].add, row.count := PlanBase.rows[n].count

    much := PLAN_Val(text), mine := PlanRows[i]
    if (much != "")
        PLAN_Set(PlanRows, i, much)

    for n, row in PlanRows
        if (n != i and "x" row.text != "x" PLAN_Num(row.add))
            row.text := PLAN_Num(row.add), row.steps := ""
    for _, row in PlanRows
        row.often := row.count

    mine.rest := !loop and i = PlanRows.Length() and much > mine.add ? Round(much - mine.add, 2) : "" ; PlanRest makes a line of it when the box is left
    if (mine.rest) {
        if (RTrim(OneSeparator(text), ".,") > 65)
            text := PLAN_Num(much)
    } else if (much != "" and (mine.add < much or RTrim(OneSeparator(text), ".,") > 65)) ; more than what is left
        text := PLAN_Num(mine.add)
    mine.steps := PlanStep(mine.steps, mine.text, text), mine.text := text
}

; A new number of sessions for the bracket that starts with this line
PlanOften(from, text) {
    global PlanRows, PlanBase
    row := PlanRows[from], row.times := PlanStep(row.times, row.often, text), g := PLAN_GroupOf(PlanRows, from), PlanBase := ""
    Loop, % g.to - from + 1
        PlanRows[from + A_Index - 1].count := PLAN_Clean(text), PlanRows[from + A_Index - 1].often := text
}

; A new line gets what is left in the last bracket, or a full session
PlanAdd:
    Critical
    PlanRead(), PlanFresh()
    If (PlanRows.Length() >= 99)
        Return
    PlanLast := PLAN_Groups(PlanRows), PlanLast := PlanLast[PlanLast.Length()]
    If (PlanLast and PlanLast.sum < 64.99)
        PlanRows.Push({name: "Striking Power", count: PlanRows[PlanLast.from].count, add: Round(65 - PlanLast.sum, 2)})
    Else
        PlanRows.Push({name: "Striking Power", count: 1, add: 65})
    PlanTop := PlanRows.Length(), PlanFresh()
    PlanShow()
Return

; The line next to it in the same bracket gets its part
PlanRemove:
    Critical
    PlanRead()
    PlanGone := PlanTop + SubStr(A_GuiControl, 3) - 21, PlanLast := PLAN_GroupOf(PlanRows, PlanGone), PlanRows[PlanGone].rest := ""
    If (PlanLast.from < PlanLast.to)
        PlanRows[PlanGone < PlanLast.to ? PlanGone + 1 : PlanGone - 1].add += PlanRows[PlanGone].add
    PlanRows.RemoveAt(PlanGone), PlanFresh()
    PlanShow()
Return

; No line left = the plan is gone, and Custom Plan with it
PlanSave:
    Critical
    PlanRead(), PlanFresh()
    GuiControlGet, PlanLoop,, pl28
    GuiControlGet, PlanExit,, pl42
    GuiControlGet, AutoPick,, au2
    PLAN_Write(PlanRows, PlanLoop, PlanExit)
    Critical, Off
    If (PlanRows.Length())
        AutoPick := "Custom Plan"
    Else If (AutoPick = "Custom Plan")
        AutoPick := ""
    GuiControl,, au2, % "|" PLAN_Names(true)
    If (AutoPick != "")
        GuiControl, ChooseString, au2, %AutoPick%
    Gosub, TabAuto
    Gosub, AutoSave
    Notify(PlanRows.Length() ? "Plan saved" : "Plan removed")
Return

; ------------------------------------------------------------
; Moving a line
; ------------------------------------------------------------

; The three lines in front of it are held: it is on a card at the mouse, and the list shows where it will land
PlanMove:
    PlanRead(), PlanFresh()
    PlanHeld := PlanTop + SubStr(A_GuiControl, 3) - 34, PlanNext := 0
    PlanCard(PlanRows[PlanHeld])
    PlanGap := PlanHeld, PlanShow()
    While GetKeyState("LButton", "P") {
        CoordMode, Mouse, Screen
        MouseGetPos, PlanMouseX, PlanMouse
        PlanCardTo(PlanMouseX, PlanMouse)
        WinGetPos,, PlanWinY,,, ahk_id %MainHwnd%
        PlanHeld := PlanMoveTo(PlanHeld, PlanMouse - PlanWinY)
        Sleep, 10
    }
    Critical
    PlanGap := 0, PLAN_Fit(PlanRows, false), PlanFresh(), PlanShow()
    PlanCard("")
Return

; The card with the line that is held, "" = away
PlanCard(row) {
    global PlanGrips
    static card, cardText
    if (!row) {
        PlanGrips.Delete(card), PlanGrips.Delete(cardText)
        Gui, PlanCard:Destroy
        return
    }

    Gui, PlanCard:New, +AlwaysOnTop -Caption +ToolWindow -DPIScale +E0x8000000 +Hwndcard ; the number: it never takes the focus
    Gui, PlanCard:Color, 0A58B8
    Gui, PlanCard:Margin, 0, 0
    Gui, PlanCard:Font, s9 cWhite Bold, Consolas
    Gui, PlanCard:Add, Text, x0 y0 w260 h28 +0x200 HwndcardText, % "  " Chr(0x2261) "  " row.name ", " PLAN_Num(row.add) " %"
    UI_Fit(card)
    Gui, 1:Default ; New makes the card the window for everything after it
    PlanGrips[card] := true, PlanGrips[cardText] := true ; the same mouse arrow as on the grip
    return card
}

; The mouse is on its three lines, like where it was taken
PlanCardTo(x, y) {
    Gui, PlanCard:Show, % "NA w260 h28 x" x - 18 " y" y - 14
}
; Puts a line where the mouse is (y in the window). Above or below the list it scrolls, a line every 0.15 s. Gives its new number
PlanMoveTo(line, y) {
    global PlanRows, PlanTop, PlanNext, PlanGap
    all := PlanRows.Length(), top := PlanTop

    if ((y < 70 or y > 216) and A_TickCount >= PlanNext)
        top := Max(0, Min(all - 5, PlanTop + (y < 70 ? -1 : 1))), PlanNext := A_TickCount + 150
    to := Max(1, Min(all, top + Max(1, Min(5, (y - 74) // 28 + 1))))
    if (to = line and top = PlanTop)
        return line

    row := PlanRows.RemoveAt(line), PlanRows.InsertAt(to, row)
    PlanTop := top, PlanGap := to, PlanShow()
    return to
}

; ------------------------------------------------------------
; Scrolling
; ------------------------------------------------------------

PlanTo(top) {
    global PlanRows, PlanTop, PlanWant
    before := A_IsCritical, PlanWant := ""
    top := Max(0, Min(PlanRows.Length() - 5, top))
    if (top = PlanTop)
        return
    Critical
    PlanRead(), PlanTop := top, PlanShow()
    Critical, % before ? before : "Off"
}

PlanWheel(wParam) {
    global OpenTab, PlanRows, PlanTop, PlanWant
    if (A_Gui != 1 or OpenTab != "PL")
        return
    PlanWant := Max(0, Min(PlanRows.Length() - 5, (PlanWant = "" ? PlanTop : PlanWant) + ((wParam >> 16 & 0xFFFF) > 0x7FFF ? 1 : -1)))
    SetTimer, PlanScroll, -10  ; many steps at once = drawn once, at the last one
    return 0  ; or it changes the training under the mouse
}

PlanScroll:
    If (OpenTab = "PL" and PlanWant != "")
        PlanTo(PlanWant)
Return

PlanDrag:
    CoordMode, Mouse, Client
    While GetKeyState("LButton", "P") {
        MouseGetPos,, PlanMouse
        PlanTo(Round((PlanMouse - 74) / 134 * PlanRows.Length() - 2.5)) ; the middle of the bar goes to the mouse
        Sleep, 15
    }
Return

; ------------------------------------------------------------
; Saving it
; ------------------------------------------------------------

; All trainings Auto can do. plan = with Custom Plan, when there is one
PLAN_Names(plan := false) {
    return "Striking Power|Strike Speed|Solo Durability|Stamina|Running Speed|Lower Body Muscle|Upper Body Muscle|Push ups (fast)|Push ups (slow)|Squats (fast)|Squats (slow)" (plan and IsObject(PLAN_Load()) ? "|Custom Plan" : "")
}

; {lines: [{name, count, add}], loop, leave} or "" when there is none. add = how much body fatigue, 65 is not written down
PLAN_Load() {
    IniRead, text, %SetFile%, Plan, Lines, %A_Space%
    IniRead, loop, %SetFile%, Plan, Loop, 1
    IniRead, leave, %SetFile%, Plan, Leave, Do Nothing
    lines := []

    Loop, Parse, text, `,
    {
        part := StrSplit(A_LoopField, ":")
        if (InStr("|" PLAN_Names() "|", "|" part[1] "|") and part[1] != "")
            lines.Push({name: part[1], count: PLAN_Clean(part[2]), add: PLAN_Val(part[3])})
    }
    PLAN_Fit(lines, loop = 1)

    return lines.Length() ? {lines: lines, loop: loop = 1, leave: leave} : ""
}

; How far he is only counts for the same lines, so another plan starts from the top
PLAN_Write(rows, loop, leave := "Do Nothing") {
    text := "", PLAN_Fit(rows, loop) ; without Loop it may stop before 65
    for _, row in rows
        text .= (text = "" ? "" : ",") row.name ":" PLAN_Clean(row.count) (row.add < 65 ? ":" PLAN_Num(row.add) : "")

    IniRead, was, %SetFile%, Plan, Lines, %A_Space%
    if (was != text) {
        IniDelete, %SetFile%, Plan, Done
        IniDelete, %SetFile%, Plan, At
        IniDelete, %SetFile%, Plan, Goal
    }
    IniWrite, %text%, %SetFile%, Plan, Lines
    IniWrite, % loop ? 1 : 0, %SetFile%, Plan, Loop
    IniWrite, %leave%, %SetFile%, Plan, Leave
}

PLAN_Clean(n) {
    return RegExMatch(n, "^\d+$") ? Max(1, Min(99, n + 0)) : 1
}