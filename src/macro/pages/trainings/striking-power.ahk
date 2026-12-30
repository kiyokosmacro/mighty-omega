; ============================================================
; macro/pages/trainings/striking-power.ahk
; The Striking Power page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildStrikingPower:
    Gui, Margin, 80, 50
    Gui, Add, Text,ym xm             vSP1           ,Rhythm
    Gui, Add, DDL, w150 ym+20 xm     vSP2           ,Do Nothing|Rhythm

    Gui, Add, Text,ym+45 xm          vSP3           ,Eating Method
    Gui, Add, DDL, w150 ym+65 xm     vSP4           ,Food|Food + Scalar

    Gui, Add, Text,ym+90 xm          vSP5           ,Stop at Body Fatigue
    Gui, Add, Edit, w60 h21 ym+110 xm    vSP6 gSPFatigueBox HwndSPFatigueHwnd Limit6, 65
    Gui, Add, UpDown, vSP19 gSPFatigueArrow -2 Range0-10000, 5000 ; -2 = the arrows do not write in the box themselves, so 18.30 works
    Gui, Add, Text, ym+114 xm+66     vSP20          ,`%
    SendMessage, 0x1501, 1, "65",, ahk_id %SPFatigueHwnd% ; grey 65 when the box is empty

    Gui, Add, Text, ym+135 xm        vSP7           ,Stamina Regen Method  
    Gui, Add, DDL, ym+155 xm w150    vSP8           ,Super Fast|Fast|Medium|Slow

    Gui, Margin, 300, 50
    Gui, Add, Text,ym xm             vSP9           ,Leave Settings
    Gui, Add, DDL, ym+20 xm w150     vSP10          ,Exit Roblox|Shutdown|Do Nothing

    Gui, Add, Text,ym+45 xm          vSP11          ,Clip Username
    Gui, Add, DDL, ym+65 xm w150     vSP12          ,Video|Screenshot|Do Nothing

    Gui, Add, Button, w100 h23 x356 y250      vSP17   gSP    ,Done
Return

TabSP:
    If (OpenTab = "SP") ; it is open already
        Return
    OpenTab := "SP"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F44A) " Strike Power Tab"
    HideOthers("StrikePower")
    ShowTab("StrikePower")
    DrawNow()
    Notify("Displaying StrikePower Tab")
Return
