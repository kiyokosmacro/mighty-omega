; ============================================================
; macro/pages/extras/menu.ahk
; The Extras page, with the buttons for push ups and running.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildExtras:
    Gui, Margin, 80, 50
    Gui, Add, Text, ym xm vex1 , Push ups / Squats

    Gui, Add, Button, ym+20 xm vex2 w80 h23 gPageMuscle, Open
    Gui, Add, Text, ym+65 xm vex3 , Run / Burn Fat

    Gui, Add, Button, ym+85 xm vex4 w80 h23 gPageRun, Open
Return

TabExtras:
    If (OpenTab = "M") ; it is open already
        Return
    OpenTab := "M"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F9F0) " Extras Tab"
    HideOthers("Extras")
    ShowTab("Extras")
    DrawNow()
    Notify("Displaying Extras Tab")
Return
