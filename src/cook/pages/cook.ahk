; ============================================================
; cook/pages/cook.ahk
; The Cook page: all recipes with their button.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildCook:
    ; three in a row
    For i, r in Recipes {
        x := 80 + Mod(i - 1, 3) * 128, y := 54 + (i - 1) // 3 * 66
        Gui, Add, Picture, % "x" x " y" y + 2 " vPic" i, % "assets\icons\recipes\" r.file ".png"
        Gui, Add, Text, % "x" x + 47 " y" y " w76 h26 vName" i, % r.name
        Gui, Add, Button, % "x" x + 46 " y" y + 27 " w60 h21 gCookClick vCook" i, Cook
        Pages.Cook.Push("Pic" i, "Name" i, "Cook" i)
    }

    ; the text is not part of the checkbox: Windows draws a dotted box around it after a click
    Gui, Add, Checkbox, % "x80 y259 w14 h16 vAptBox gAptClick Checked" (Aptitude = 1)
    Gui, Add, Text, x98 y260 w140 h16 vAptText gAptTextClick, Aptitude (cooks faster)
    Gui, Add, Button, x244 y255 w112 h24 vCanButton gCanCheck, What can I cook?
    Gui, Add, Button, x362 y255 w90 h24 vNeedButton gPageIngredients, Ingredients
    Pages.Cook.Push("AptBox", "AptText", "CanButton", "NeedButton")
Return

TabCook:
    ShowPage("Cook")
Return

AptTextClick:
    GuiControl, 1:, AptBox, % !Aptitude

AptClick:
    GuiControlGet, Aptitude, 1:, AptBox
    IniWrite, %Aptitude%, %Ini%, Settings, Aptitude
    DropFocus()
Return
