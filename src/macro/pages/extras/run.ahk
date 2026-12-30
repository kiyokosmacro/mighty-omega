; ============================================================
; macro/pages/extras/run.ahk
; The page for running and burning fat, in Extras.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildRun:
    ; Run / Burn Fat
    Gui, Add, Text, ym xm              vru1           ,Mode
    Gui, Add, DDL, w150 ym+20 xm       vru2 ,Run + Eat|Run + Starve|Run + Knock|Burn Fat

    Gui, Add, Button, w100 h23 x356 y250   vru17 grunmacro ,Done
    Gui, Add, Picture, w9 h9 x459 y44 vru18 gTabExtras, assets\icons\buttons\close.png
    Gui, Add, Text, w20 h20 x453 y39 +BackgroundTrans vru21 gTabExtras
Return

PageRun:
    OpenTab := "RU"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F3C3) " Run / Burn Fat"
    HideOthers("Run")
    ShowTab("Run")
    DrawNow()
Return
