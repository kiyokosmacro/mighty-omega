; ============================================================
; macro/pages/trainings/weight.ahk
; The Weight page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildWeight:
    Gui, Margin, 80, 50
    Gui, Add, Text,ym xm             vW1            ,Focused Level
    Gui, Add, DDL, w150 ym+20 xm     vW2            ,6|5|4|3|2|1|All

    Gui, Add, Text,ym+45 xm          vW3            ,Eating Method 
    Gui, Add, DDL, w150 ym+65 xm     vW4            ,Food|Food + Protein

    Gui, Add, Text,ym+90 xm          vW5            ,Stop at Body Fatigue
    Gui, Add, Edit, w60 h21 ym+110 xm    vW6 gSPFatigueBox HwndWeightFatigueHwnd Limit6, 65
    Gui, Add, UpDown, vW15 gSPFatigueArrow -2 Range0-10000, 5000
    Gui, Add, Text, ym+114 xm+66     vW16           ,`%
    SendMessage, 0x1501, 1, "65",, ahk_id %WeightFatigueHwnd%

    Gui, Add, Text, ym+135 xm        vW7            ,Stamina Amount  
    Gui, Add, DDL, ym+155 xm w150    vW8            ,High 1k+|Medium 600-1k|Low >600

    Gui, Margin, 300, 50
    Gui, Add, Text,ym xm             vW9            ,Leave Settings
    Gui, Add, DDL, ym+20 xm w150     vW10           ,Exit Roblox|Shutdown|Do Nothing

    Gui, Add, Text,ym+45 xm          vW11           ,Clip Username
    Gui, Add, DDL, ym+65 xm w150     vW12           ,Video|Screenshot|Do Nothing

    Gui, Add, Button, w100 h23 x356 y250 vW17  gWeight  ,Done
Return

TabWeight:
    If (OpenTab = "W") ; it is open already
        Return
    OpenTab := "W"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F3CB) . Chr(0x200D) " Weight Tab"
    HideOthers("Weight")
    ShowTab("Weight")
    DrawNow()
    Notify("Displaying Weight Tab")
Return
