; ============================================================
; macro/pages/trainings/treadmill.ahk
; The Treadmill page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildTreadmill:
    Gui, Margin, 80, 50
    Gui, Add, Text,ym xm             vT1            ,Focused Stat 
    Gui, Add, DDL, w150 ym+20 xm     vT2            ,Stamina|Running Speed

    Gui, Add, Text,ym+45 xm          vT3            ,Focused Level  
    Gui, Add, DDL, w150 ym+65 xm     vT4            ,5|4|3|2|1|All

    Gui, Add, Text,ym+90 xm          vT5            ,Eating Method 
    Gui, Add, DDL, w150 ym+110 xm    vT6            ,Food

    Gui, Add, Text, ym+135 xm        vT7            ,Stop at Body Fatigue
    Gui, Add, Edit, w60 h21 ym+155 xm    vT8 gSPFatigueBox HwndTreadFatigueHwnd Limit6, 65
    Gui, Add, UpDown, vT19 gSPFatigueArrow -2 Range0-10000, 5000
    Gui, Add, Text, ym+159 xm+66     vT20           ,`%
    SendMessage, 0x1501, 1, "65",, ahk_id %TreadFatigueHwnd%

    Gui, Margin, 300, 50
    Gui, Add, Text,ym xm             vT9            ,Stamina Amount  
    Gui, Add, DDL, ym+20 xm w150     vT10           ,High 1k+|Medium 600-1k|Low >600

    Gui, Add, Text,ym+45 xm          vT11           ,Leave Settings
    Gui, Add, DDL, ym+65 xm w150     vT12           ,Exit Roblox|Shutdown|Do Nothing

    Gui, Add, Text, ym+90 xm         vT13           ,Clip Username
    Gui, Add, DDL, ym+110 xm w150    vT14           ,Video|Screenshot|Do Nothing

    Gui, Add, Button, w100 h23 x356 y250      vT21 gTreadmill,Done
Return

TabTreadmill:
    If (OpenTab = "T") ; it is open already
        Return
    OpenTab := "T"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F3C3) " Treadmill Tab"
    HideOthers("Treadmill")
    ShowTab("Treadmill")
    DrawNow()
    Notify("Displaying Treadmill Tab")
Return
