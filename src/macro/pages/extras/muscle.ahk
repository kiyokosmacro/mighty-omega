; ============================================================
; macro/pages/extras/muscle.ahk
; The page for push ups and squats, in Extras.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildMuscle:
    ; Push ups / Squats
    Gui, Add, Text, ym xm              vmu1           ,Exercise
    Gui, Add, DDL, w150 ym+20 xm       vmu2 gMuscleGoal ,Push ups|Squats

    Gui, Add, Text, ym+45 xm           vmu3           ,Speed
    Gui, Add, DDL, w150 ym+65 xm       vmu4           ,Fast (strike power)|Slow (upper body)

    Gui, Add, Text, ym+90 xm           vmu5           ,Eating Method
    Gui, Add, DDL, w150 ym+110 xm      vmu6           ,Food|Food + Protein

    Gui, Add, Text, ym+135 xm          vmu7           ,Stop at Body Fatigue
    Gui, Add, Edit, w60 h21 ym+155 xm      vmu8 gSPFatigueBox HwndMuscleFatigueHwnd Limit6, 65
    Gui, Add, UpDown, vmu19 gSPFatigueArrow -2 Range0-10000, 5000
    Gui, Add, Text, ym+159 xm+66       vmu20          ,`%
    SendMessage, 0x1501, 1, "65",, ahk_id %MuscleFatigueHwnd%

    Gui, Margin, 300, 50
    Gui, Add, Text, ym xm              vmu9           ,Leave Settings
    Gui, Add, DDL, ym+20 xm w150       vmu10          ,Exit Roblox|Shutdown|Do Nothing

    Gui, Add, Text, ym+45 xm           vmu11          ,Clip Username
    Gui, Add, DDL, ym+65 xm w150       vmu12          ,Video|Screenshot|Do Nothing

    Gui, Add, Button, w100 h23 x356 y250   vmu17 gmuscle  ,Done
    Gui, Add, Picture, w9 h9 x459 y44 vmu18 gTabExtras, assets\icons\buttons\close.png
    Gui, Add, Text, w20 h20 x453 y39 +BackgroundTrans vmu21 gTabExtras

    Gui, Margin, 80, 50
Return

PageMuscle:
    OpenTab := "MU"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F4AA) " Push ups / Squats"
    HideOthers("Muscle")
    ShowTab("Muscle")
    DrawNow()
Return

; The speed list says what you gain, that is different for push ups and squats
MuscleGoal:
    GuiControlGet, Exercise,, mu2
    GuiControlGet, SpeedText,, mu4
    GuiControl,, mu4, % Exercise = "Squats" ? "|Fast (running speed)|Slow (lower body)" : "|Fast (strike power)|Slow (upper body)"
    If (SpeedText != "")
        GuiControl, ChooseString, mu4, % SubStr(SpeedText, 1, 4)
Return
