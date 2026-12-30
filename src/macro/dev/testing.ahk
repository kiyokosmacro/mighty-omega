; ============================================================
; macro/dev/testing.ahk
; The Dev testing page and the folder with the logs. Never in a setup, the macro works the same without this file.
; DevMode=1 under [Additional_Settings] in settings.ini switches it on, see docs/contents/01_SETUP.md.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The page
; ------------------------------------------------------------

BuildDev:
    IniRead, DevMode, %SetFile%, Additional_Settings, DevMode, 0

    If (DevMode = 1) {
        DEV_LogFolder()
        IniRead, DevTesting, %SetFile%, Additional_Settings, DevTesting, 0
        IniRead, TestEatAt, %SetFile%, Additional_Settings, TestEatAt, 85
        Gui, Add, Text, ym+100 xm+220 vm12, Dev testing
        Gui, Add, Button, ym+120 xm+220 vm13 w80 gPageDev, Open

        ; the page behind that button
        Gui, Add, Checkbox, ym+4 xm vdv1 gDevSave, Eat at
        Gui, Add, Edit, ym xm+66 w50 h20 Limit6 vdv3 gDevSave HwndEatAtHwnd, %TestEatAt%
        Gui, Add, Text, ym+4 xm+122 vdv2, `% hunger (1-93, normal is 20)
        Gui, Add, Picture, w9 h9 x459 y44 vdv5 gTabSettings, assets\icons\buttons\close.png
        Gui, Add, Text, w20 h20 x453 y39 +BackgroundTrans vdv6 gTabSettings
        Gui, Font, underline c0A58B8
        Gui, Add, Text, ym+34 xm vdv10 gOpenLogs HwndLogsHwnd, Open logs
        Gui, Font, norm cBlack

        If (DevTesting = 1)
            GuiControl,, dv1, 1
        If (IsLabel("BuildDevAuto")) ; only on the PC of the owner
            Gosub, % "BuildDevAuto"
    }
Return

PageDev:
    OpenTab := "DV"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F9EA) " Dev testing"
    HideOthers("Dev")
    ShowTab("Dev")
    DrawNow()
Return

DevSave:
    CleanNumber("dv3", EatAtHwnd)
    GuiControlGet, DevTesting,, dv1
    GuiControlGet, TestEatAt,, dv3
    TestEatAt := RTrim(StrReplace(OneSeparator(TestEatAt), ",", "."), ".")
    IniWrite, %DevTesting%, %SetFile%, Additional_Settings, DevTesting
    IniWrite, %TestEatAt%, %SetFile%, Additional_Settings, TestEatAt
Return

; The number of the page, 20 when it is off
DEV_EatAt() {
    global DevMode, dv1, dv3
    If (DevMode != 1 or dv1 != 1)
        Return 20
    at := Min(FatigueValue(dv3), 93) ; eating stops at 95, so higher would never end
    Notify("TEST: eating at " at "% hunger")
    Return at
}

; ------------------------------------------------------------
; Logs
; ------------------------------------------------------------

; Makes the folder, deletes what is older than 7 days and starts a new file when one gets too big
DEV_LogFolder() {
    FileCreateDir, %LogDir%\Pictures

    Loop, Files, %LogDir%\*.*, R
    {
        age := A_Now
        EnvSub, age, %A_LoopFileTimeModified%, Days
        If (age >= 7)
            FileDelete, %A_LoopFileLongPath%
        Else If (A_LoopFileExt = "txt" and A_LoopFileSize > 5000000 and !InStr(A_LoopFileName, "_old"))
            FileMove, %A_LoopFileLongPath%, % LogDir "\" SubStr(A_LoopFileName, 1, -4) "_old.txt", 1
    }
}

OpenLogs:
    Run, explorer.exe "%LogDir%"
Return
