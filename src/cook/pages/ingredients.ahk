; ============================================================
; cook/pages/ingredients.ahk
; What every recipe needs. The X goes back to the Cook page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildIngredients:
    y := 52
    For i, r in Recipes {
        text := ""
        For _, need in r.needs
            text .= (text = "" ? "" : ", ") need[2] " " need[1]

        ; two lines when it is long, 45 letters fit. The best ones have a grey line under the name
        tall := StrLen(text) > 45 or r.best != ""
        Gui, Font, Bold
        Gui, Add, Text, % "x79 y" y " w112 h14 vNeedName" i, % r.name
        Gui, Font, Norm
        Gui, Add, Text, % "x193 y" y " w268 h" (tall ? 27 : 14) " vNeedText" i, %text%
        Pages.Ingredients.Push("NeedName" i, "NeedText" i)

        If (r.best != "") {
            Gui, Font, c808080
            Gui, Add, Text, % "x79 y" y + 13 " w112 h14 vNeedBest" i, % r.best
            Gui, Font, cBlack
            Pages.Ingredients.Push("NeedBest" i)
        }

        y += tall ? 33 : 21
    }

    Gui, Add, Picture, x449 y43 w9 h9 vNeedX, assets\icons\buttons\close.png
    Gui, Add, Text, x442 y37 w22 h20 +BackgroundTrans vNeedClose gTabCook
    Pages.Ingredients.Push("NeedX", "NeedClose")
Return

PageIngredients:
    ShowPage("Ingredients")
Return
