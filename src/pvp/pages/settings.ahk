; ============================================================
; pvp/pages/settings.ahk
; The Settings page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The page
; ------------------------------------------------------------

BuildSettings:
    ; Settings
    Gui, Add, Checkbox, % "x79 y54 w14 h16 vWinBox gWinClick Checked" (WithWindows != "")

    Gui, Add, Text, x97 y55 w140 h16 vWinText gWinTextClick, Start with Windows
    Gui, Add, Checkbox, % "x79 y78 w14 h16 vStartBox gStartBoxClick Checked" (InTray = 1)
    Gui, Add, Text, x97 y79 w140 h16 vStartText gStartTextClick, Start in tray

    Gui, Add, Checkbox, % "x79 y102 w14 h16 vTrayBox gTrayBoxClick Checked" (ToTray = 1)
    Gui, Add, Text, x97 y103 w140 h16 vTrayText gTrayTextClick, Close to tray

    Gui, Add, Text, x79 y132 w140 h16 vUpTitle, Updates
    Gui, Add, Checkbox, x79 y151 w14 h16 vUpBox gUpdateAuto
    Gui, Add, Text, x97 y152 w140 h16 vUpAuto gUpdateAutoText, Update automatically

    Gui, Add, Button, x79 y174 w170 h24 vUpButton gUpdateButton, Check for updates
    Pages.Settings := ["WinBox", "WinText", "StartBox", "StartText", "TrayBox", "TrayText", "UpTitle", "UpBox", "UpAuto", "UpButton"]
Return

TabSettings:
    ShowPage("Settings")
Return

; ------------------------------------------------------------
; Windows and tray
; ------------------------------------------------------------

WinTextClick:
    GuiControlGet, got, 1:, WinBox
    GuiControl, 1:, WinBox, % !got

WinClick:
    GuiControlGet, got, 1:, WinBox
    If (got)
        RegWrite, REG_SZ, %RunList%, Kiyoko's PvP, % (A_IsCompiled ? "" : """" A_AhkPath """ ") """" A_ScriptFullPath """ /tray"
    Else
        RegDelete, %RunList%, Kiyoko's PvP
Return

; The window stays away at the start, a double click on the icon next to the clock opens it
StartTextClick:
    GuiControl, 1:, StartBox, % !InTray

StartBoxClick:
    GuiControlGet, InTray, 1:, StartBox
    IniWrite, %InTray%, %Ini%, Settings, StartInTray
Return

TrayTextClick:
    GuiControl, 1:, TrayBox, % !ToTray

TrayBoxClick:
    GuiControlGet, ToTray, 1:, TrayBox
    IniWrite, %ToTray%, %Ini%, Settings, CloseToTray
Return

; ------------------------------------------------------------
; Updates
; ------------------------------------------------------------

; Updates
UpdateAutoText:
    GuiControl, 1:, UpBox, % !UP.auto

UpdateAuto:
    GuiControlGet, got, 1:, UpBox
    UP_SetAuto(got)
Return

UpdateButton:
    GuiControl, 1:Focus, Box1 ; or Windows draws a dotted box in the button
    UP_Click()
Return

UpdateLater:
    GuiControl, 1:Focus, Box1
    UP_Bar("")
Return

; For src\shared\update: the text on the button. 
UP_Look(text) {
    GuiControl, 1:, UpButton, %text%
}
