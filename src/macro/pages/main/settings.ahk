; ============================================================
; macro/pages/main/settings.ahk
; The Settings page: webhook, video clips and updates.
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
    SavedHook := WH_Url()
    IniRead, SavedUser, %SetFile%, Notifications, UserID, %A_Space%
    SavedUser := RegExReplace(SavedUser, "\D")

    ; Each box is made of pieces next to each other: lines, white edges, the text and the save icon.
    ; Nothing lies on top of something else, an icon on or in a normal box disappeared after a click
    Gui, Add, Text, ym xm vm7 , Webhook
    Gui, Font, underline c0A58B8
    Gui, Add, Text, ym x200 w80 Right vm34 gTestWebhook HwndTestHwnd, Send test
    OnMessage(0x20, "LinkCursor") ; the hand on the links
    Gui, Font, norm cBlack
    Gui, Add, Edit, x85 y74 w170 h16 vm8 -E0x200 -Border -Multi Password, %SavedHook%
    Gui, Add, Picture, x255 y71 w24 h19 vm20 gSaveWebhook, assets\icons\buttons\save.png

    Gui, Add, Text, ym+45 xm vm9 , User ID
    Gui, Add, Edit, x85 y119 w170 h16 vm10 -E0x200 -Border -Multi Number, %SavedUser%
    Gui, Add, Picture, x255 y116 w24 h19 vm21 gSaveUserID, assets\icons\buttons\save.png
    BoxPart := 22
    for _, BoxY in [70, 115]
        for _, p in [[80, 0, 200, 1, "C8C8C8"], [80, 20, 200, 1, "868686"], [80, 1, 1, 19, "C8C8C8"], [279, 1, 1, 19, "C8C8C8"], [81, 1, 174, 3, "FFFFFF"], [81, 4, 4, 16, "FFFFFF"]]
            Gui, Add, Progress, % "x" p[1] " y" BoxY + p[2] " w" p[3] " h" p[4] " Background" p[5] " vm" BoxPart++

    ; Which app makes the video clip, and its key
    IniRead, ClipWith, %SetFile%, Recording, ClipWith, Roblox
    ClipWith := InStr(ClipWith, "Medal") ? "Medal" : InStr(ClipWith, "OBS") ? "OBS" : "Roblox" ; the names were longer before

    Gui, Add, Text, ym xm+220 vm17, Video clips with
    Gui, Add, DDL, ym+20 xm+220 w90 vm18 gClipApp, Roblox|Medal|OBS
    Gui, Add, DDL, ym+20 xm+316 w54 vm19 gClipKeySave, F1|F2|F3|F4|F5|F6|F7|F8
    GuiControl, ChooseString, m18, %ClipWith%
    Gui, Add, Text, ym+45 xm+220 vm35, Open folder
    Gui, Font, underline c0A58B8
    Gui, Add, Text, ym+66 xm+220 vm36 gOpenVideos HwndVideosHwnd, Videos
    Gui, Add, Text, ym+66 xm+276 vm37 gOpenShots HwndShotsHwnd, Screenshots
    Gui, Font, norm cBlack

    ; Updates, the same as in Blip
    Gui, Add, Text, ym+100 xm vm38, Updates
    Gui, Add, Checkbox, ym+119 xm w14 h16 vm39 gUpdateAuto
    Gui, Add, Text, ym+120 xm+18 w140 h16 vm40 gUpdateAutoText, Update automatically

    Gui, Add, Button, ym+142 xm w200 h24 vm41 gUpdateButton, Check for updates
Return

TabSettings:
    If (OpenTab = "S") ; it is open already
        Return
    OpenTab := "S"
    HoldDraw()
    GuiControl,, title, % Chr(0x2699) " Settings Tab"
    HideOthers("Settings")
    ShowTab("Settings")
    Gosub, ClipBox
    DrawNow()
    Notify("Displaying Settings Tab")
Return

; ------------------------------------------------------------
; Webhook
; ------------------------------------------------------------

; Saves what is new in the two boxes. Runs when somebody leaves a box, closes the window or sends a test, so nobody
; has to press the save icons. A wrong link is only said once, unless say is true
SaveBoxes(say := false) {
    static wrong := "-"

    GuiControlGet, hook, 1:, m8
    If (ErrorLevel) ; no window: empty here does not mean that it was deleted
        Return
    GuiControlGet, user, 1:, m10
    hook := Trim(hook), user := RegExReplace(user, "\D")

    If !(hook == WH_Url()) and (say or !(hook == wrong)) {
        Gosub, SaveWebhook
        wrong := (hook == WH_Url()) ? "-" : hook
    }
    If !("x" user == "x" RegExReplace(WH_Mention(), "\D"))
        Gosub, SaveUserID
}

SaveWebhook:
    GuiControlGet, NewWebhook, 1:, m8
    NewWebhook := Trim(NewWebhook)
    If (NewWebhook == WH_Url() and A_TickCount - HookSavedAt < 1000) ; leaving the box saved it just now
        Return
    If (NewWebhook = "") {
        SEC_Save("Notifications", "Webhook", "")
    } else If RegExMatch(NewWebhook, "i)^https://(\w+\.)?discord(app)?\.com/api/webhooks/\d+/\S+$") {
        SEC_Save("Notifications", "Webhook", NewWebhook)
    } else {
        Notify("This is not a Discord webhook link")
        Return
    }

    HookSavedAt := A_TickCount
    Notify(NewWebhook = "" ? "Webhook removed" : "Webhook saved")
    GuiControl, 1:, m20, *w24 *h19 assets\icons\buttons\saved.png
    SetTimer, SaveIcons, -1200
Return

SaveUserID:
    GuiControlGet, NewUserID, 1:, m10
    NewUserID := RegExReplace(NewUserID, "\D")
    If (A_TickCount - UserSavedAt < 1000 and "x" NewUserID == "x" RegExReplace(WH_Mention(), "\D"))
        Return
    If (NewUserID = "")
        IniDelete, %SetFile%, Notifications, UserID
    else
        IniWrite, <@%NewUserID%>, %SetFile%, Notifications, UserID
    UserSavedAt := A_TickCount
    Notify(NewUserID = "" ? "User ID removed" : "User ID saved")
    GuiControl, 1:, m21, *w24 *h19 assets\icons\buttons\saved.png
    SetTimer, SaveIcons, -1200
Return

; Sends one message, so users see if their link is right
TestWebhook:
    If (Testing)
        Return

    GuiControlGet, NewWebhook,, m8
    If (Trim(NewWebhook) = "") {
        Notify("Put your webhook link in first")
        Return
    }

    SaveBoxes(true) ; the user ID too, or the test comes without a ping
    If !(Trim(NewWebhook) == WH_Url()) ; it was not a webhook link
        Return

    Testing := true ; no second click until the text is back
    GuiControl,, m34, Sending...
    Notify("Sending a test to Discord")
    TestSaid := WH_Test()
    Notify(TestSaid)
    GuiControl,, m34, % InStr(TestSaid, "Test sent") = 1 ? "Done!" : "Failed"
    SetTimer, TestReady, -2000
Return

TestReady:
    GuiControl,, m34, Send test
    Testing := false
Return

; The check mark goes back to the save icon
SaveIcons:
    GuiControl,, m20, *w24 *h19 assets\icons\buttons\save.png
    GuiControl,, m21, *w24 *h19 assets\icons\buttons\save.png
Return

; ------------------------------------------------------------
; Video clips
; ------------------------------------------------------------

ClipApp:
    GuiControlGet, ClipWith,, m18
    IniWrite, %ClipWith%, %SetFile%, Recording, ClipWith
    Gosub, ClipBox
Return

ClipKeySave:
    GuiControlGet, ClipWith,, m18
    GuiControlGet, ClipKey,, m19
    IniWrite, %ClipKey%, %SetFile%, Recording, % InStr(ClipWith, "OBS") ? "KeyOBS" : "KeyMedal"
Return

; Every app has its own key, Roblox is always F12
ClipBox:
    GuiControlGet, ClipWith,, m18
    ; F12 is only in the list for Roblox, where it is grey and can not be changed
    GuiControl,, m19, % (ClipWith = "Roblox") ? "|F12" : "|F1|F2|F3|F4|F5|F6|F7|F8"
    GuiControl, ChooseString, m19, % ClipKeyOf(ClipWith)
    GuiControl, % (ClipWith = "Roblox") ? "Disable" : "Enable", m19
    ; only for Roblox it is known where the videos are
    GuiControl, % (ClipWith = "Roblox") ? "Show" : "Hide", m36
    GuiControlGet, Row, Pos, m35
    GuiControl, MoveDraw, m37, % "x" RowX + (ClipWith = "Roblox" ? 56 : 0)
Return

OpenVideos:
    If FileExist(WH_UserFolder(0x0E) "\Roblox")
        Run, % "explorer.exe """ WH_UserFolder(0x0E) "\Roblox"""
    else
        Notify("No Roblox videos yet")
Return

OpenShots:
    Run, % "explorer.exe """ WH_ProofFolder() """"
Return

; ------------------------------------------------------------
; Updates
; ------------------------------------------------------------

UpdateAutoText:
    GuiControl, 1:, m39, % !UP.auto

UpdateAuto:
    GuiControlGet, UpdateOn, 1:, m39
    UP_SetAuto(UpdateOn)
Return

UpdateButton:
    GuiControl, 1:Focus, m39 ; or Windows draws a dotted box in the button
    UP_Click()
Return

UpdateLater:
    GuiControl, 1:Focus, m39
    UP_Bar("")
Return

; For src\shared\update: the text on the button. When a training runs there is no window
UP_Look(text) {
    global MainHwnd
    If (DllCall("IsWindow", "Ptr", MainHwnd))
        GuiControl, 1:, m41, %text%
}
