; ============================================================
; macro/pages/trainings/durability.ahk
; The Solo Durability page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildDurability:
    Gui, Margin, 80, 50
    Gui, Add, Text,ym xm             vd1            ,Eating Method
    Gui, Add, DDL, w150 ym+20 xm     vd2            ,Food

    Gui, Add, Text,ym+45 xm          vd11           ,Stop at HP `%
    Gui, Add, DDL, ym+65 xm w150     vd12           ,20|30|40|50|60

    Gui, Add, Text,ym+90 xm          vd3            ,Stop at Body Fatigue
    Gui, Add, Edit, w60 h21 ym+110 xm    vd4 gSPFatigueBox HwndDuraFatigueHwnd Limit6, 65
    Gui, Add, UpDown, vd19 gSPFatigueArrow -2 Range0-10000, 5000
    Gui, Add, Text, ym+114 xm+66     vd20           ,`%
    SendMessage, 0x1501, 1, "65",, ahk_id %DuraFatigueHwnd%

    Gui, Margin, 300, 50
    Gui, Add, Text,ym xm             vd7            ,Leave Settings
    Gui, Add, DDL, ym+20 xm w150     vd8            ,Exit Roblox|Shutdown|Do Nothing

    Gui, Add, Text,ym+45 xm          vd9            ,Clip Username
    Gui, Add, DDL, ym+65 xm w150     vd10           ,Video|Screenshot|Do Nothing

    Gui, Add, Button, w100 h23 x356 y250      vd15  gDura    ,Done
Return

TabDura:
    If (OpenTab = "D") ; it is open already
        Return
    OpenTab := "D"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F6E1) " Durability Tab"
    HideOthers("Durability")
    ShowTab("Durability")
    DrawNow()
    Notify("Displaying Durability Tab")
Return
