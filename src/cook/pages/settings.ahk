; ============================================================
; cook/pages/settings.ahk
; The Settings page: updates.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildSettings:
    Gui, Add, Text, x79 y54 w140 h16 vUpTitle, Updates
    Gui, Add, Checkbox, x79 y73 w14 h16 vUpBox gUpdateAuto
    Gui, Add, Text, x97 y74 w140 h16 vUpAuto gUpdateAutoText, Update automatically
    Gui, Add, Button, x79 y96 w170 h24 vUpButton gUpdateButton, Check for updates
    Pages.Settings.Push("UpTitle", "UpBox", "UpAuto", "UpButton")
Return

TabSettings:
    ShowPage("Settings")
Return

UpdateAutoText:
    GuiControl, 1:, UpBox, % !UP.auto

UpdateAuto:
    GuiControlGet, got, 1:, UpBox
    UP_SetAuto(got), DropFocus()
Return

UpdateButton:
    DropFocus(), UP_Click()
Return

UpdateLater:
    DropFocus(), UP_Bar("")
Return

; For src\shared\update: the text on the button
UP_Look(text) {
    GuiControl, 1:, UpButton, %text%
}
