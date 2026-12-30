; ============================================================
; macro/pages/trainings/strike-speed.ahk
; The Strike Speed page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildStrikeSpeed:
    Gui, Margin, 80, 50
    Gui, Add, Text,ym xm             vSS1           ,Eating Method
    Gui, Add, DDL, w150 ym+20 xm     vSS2           ,Food|Food + Scalar

    Gui, Add, Text,ym+45 xm          vSS3           ,Stop at Body Fatigue
    Gui, Add, Edit, w60 h21 ym+65 xm     vSS4 gSPFatigueBox HwndSSFatigueHwnd Limit6, 65
    Gui, Add, UpDown, vSS19 gSPFatigueArrow -2 Range0-10000, 5000
    Gui, Add, Text, ym+69 xm+66      vSS20          ,`%
    SendMessage, 0x1501, 1, "65",, ahk_id %SSFatigueHwnd%

    Gui, Margin, 300, 50
    Gui, Add, Text,ym xm             vSS7           ,Leave Settings
    Gui, Add, DDL, ym+20 xm w150     vSS8           ,Exit Roblox|Shutdown|Do Nothing

    Gui, Add, Text,ym+45 xm          vSS9           ,Clip Username
    Gui, Add, DDL, ym+65 xm w150     vSS10          ,Video|Screenshot|Do Nothing

    Gui, Add, Button, w100 h23 x356 y250      vSS14   gSS    ,Done
Return

TabSS:
    If (OpenTab = "SS") ; it is open already
        Return
    OpenTab := "SS"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F94A) " Strike Speed Tab"
    HideOthers("StrikeSpeed")
    ShowTab("StrikeSpeed")
    DrawNow()
    Notify("Displaying StrikeSpeed Tab")
Return
