; ============================================================
; cook/pages/can-cook.ahk
; The page What can I cook?: looks in the bag and shows what is ready and what is missing.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildCan:
    CanRows := [] ; which recipe is on which line

    Loop, % Recipes.Length() {
        y := 50 + (A_Index - 1) * 26
        Gui, Font, Bold
        Gui, Add, Text, % "x79 y" y " w112 h26 vCanName" A_Index
        Gui, Font, Norm
        Gui, Add, Text, % "x193 y" y " w248 h26 vCanText" A_Index
        Gui, Add, Button, % "x376 y" y - 4 " w60 h21 gCanClick vCanCook" A_Index, Cook
        Pages.Can.Push("CanName" A_Index, "CanText" A_Index, "CanCook" A_Index)
    }

    Gui, Add, Picture, x449 y43 w9 h9 vCanX, assets\icons\buttons\close.png
    Gui, Add, Text, x442 y37 w22 h20 +BackgroundTrans vCanClose gTabCook
    Pages.Can.Push("CanX", "CanClose")
Return

; The button on the Cook page
CanCheck:
    If (Cooking != "")
        Return

    If (!HUD_Window()) {
        MsgBox, 262192, Kiyoko's AutoCook, Roblox is not open.
        Return
    }

    If (OthersTrain()) {
        MsgBox, 262192, Kiyoko's AutoCook, Kiyoko's Mighty Omega Macro is training right now. Both need your mouse, so stop that one first.
        Return
    }

    Gui, 1:Hide ; it would stand in front of the bag
    TrainingMark(true), Cooking := "Looking in your bag"
    Notify("Looking in your bag")
    Seen := CookPeek()
    Cooking := "", TrainingMark(false)

    If (IsObject(Seen))
        CanFill(CookStock(Seen))
    Gui, 1:Show
    If (!IsObject(Seen))
        MsgBox, 262192, Kiyoko's AutoCook, Could not open your inventory. Are you in the game and not in a menu? NVIDIA game filters`, ReShade and HDR have to be off.
Return

CanClick:
    CanPick := CanRows[RegExReplace(A_GuiControl, "\D")]
    ShowPage("Cook") ; the list is old after cooking
    CookStart(Recipes[CanPick])
Return

; What is ready comes first, the rest below it in grey
CanFill(have) {
    global MainHwnd, CanRows
    ready := [], rest := []
    For i, r in Recipes
        CookLacks(r, have) = "" ? ready.Push(i) : rest.Push(i)

    CanRows := []
    For _, list in [ready, rest]
        For _, i in list
            CanRows.Push(i)

    ; the text ends left of the X, 41 letters fit on a line. The same space below every recipe, also when one needs two lines
    texts := [], high := [], left := 234, y := 50
    For n, i in CanRows {
        lacks := CookLacks(Recipes[i], have)
        times := lacks = "" ? CookTimes(Recipes[i], have) : ""
        texts[n] := lacks != "" ? "Missing: " lacks : times = "" ? "You have everything" : "You can cook " times
        high[n] := StrLen(texts[n]) > 41 ? 26 : 13, left -= high[n]
    }
    gap := Min(13, left // (CanRows.Length() - 1))

    ShowPage("Can"), HoldDraw()
    For n, i in CanRows {
        lacks := CookLacks(Recipes[i], have)
        For _, part in ["CanName", "CanText"] {
            Gui, 1:Font, % (part = "CanName" ? "Bold" : "Norm") (lacks = "" ? " cBlack" : " c808080")
            GuiControl, 1:Font, % part n
        }
        GuiControl, 1:, % "CanName" n, % Recipes[i].name
        GuiControl, 1:, % "CanText" n, % texts[n]
        GuiControl, 1:Move, % "CanName" n, % "y" y " h" high[n]
        GuiControl, 1:Move, % "CanText" n, % "y" y " h" high[n] " w" (lacks = "" ? 176 : 248)
        GuiControl, 1:Move, % "CanCook" n, % "y" y - 4
        y += high[n] + gap
        GuiControl, % lacks = "" ? "1:Show" : "1:Hide", % "CanCook" n
    }
    Gui, 1:Font, Norm cBlack
    UI_Fit(MainHwnd)
    DrawNow()
    Notify("You can cook " ready.Length() " of " Recipes.Length())
}
