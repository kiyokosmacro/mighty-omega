; ============================================================
; macro/window/frame.ahk
; The main window: the frame, the icons on the left, moving and closing it.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Building it
; ------------------------------------------------------------

BuildWindow:
    OnMessage(0x201, "ClickedAway")
    OnMessage(0x111, "ButtonClicked")

    Gui,+AlwaysOnTop -DPIScale -Caption +LastFound +HwndMainHwnd +E0x2000000 ; the number: Windows shows the picture only when it is finished
    Gui, Font, cBlack, Consolas

    ; made before the drag bar, so they are on top of it and get the clicks
    Gui, Font, s12 Bold
    Gui, Add, Text, x424 y6 w24 h20 Center gGuiMini HwndMiniHwnd, % Chr(0x2014)
    MiniSetup(MiniHwnd)
    Gui, Add, Text, x450 y6 w24 h20 Center gGuiClose, X
    Gui, Font, s8 Norm

    ; the pictures have the exact size, making them smaller here looks pixelated
    Gui, Add, Picture, x22 y10 gTabHome, assets\logos\macro\logo_small.png
    Gui, Add, Text, x15 y4 w40 h26 +BackgroundTrans gTabHome

    ; not higher than 30, or it covers the first icon and takes its clicks
    Gui, Add, Text,x15 y10 w450 h30 +BackgroundTrans Center gMove HwndNoFocusHwnd, Version: %Version%
    Gui, Margin, 15, 9 ; else it goes by the size of the letters, that is different at 125 %
    Gui, Add, GroupBox, xm ym+20 w40 h260
    Gui, Add, GroupBox, xm+50 ym+20 w411 h260 vTitle, % Chr(0x1F3E1) " Home"
    Gui, Add, Picture,  xm+6 ym+216 gTabAuto, assets\icons\tabs\auto.png
    Gui, Add, Picture, w27 h27 xm+6 ym+33 gTabDura, assets\icons\tabs\dura.png
    Gui, Add, Picture, w24 h27 xm+7 ym+63 gTabSP, assets\icons\tabs\sp.png
    Gui, Add, Picture, w27 h27 xm+6 ym+94 gTabSS, assets\icons\tabs\ss.png
    Gui, Add, Picture, w27 h27 xm+6 ym+124 gTabTreadmill, assets\icons\tabs\treadmill.png
    Gui, Add, Picture, w27 h27 xm+6 ym+155 gTabWeight, assets\icons\tabs\weight.png
    Gui, Add, Picture, w24 h24 xm+8 ym+185 gTabExtras, assets\icons\tabs\extras.png
    Gui, Add, Picture, w26 h26 xm+7 ym+246 gTabSettings, assets\icons\tabs\settings.png

    ; the whole square around an icon can be clicked, not only the picture
    Gui, Add, Text, xm+2 ym+214 w36 h31 +BackgroundTrans gTabAuto
    Gui, Add, Text, xm+2 ym+31 w36 h31 +BackgroundTrans gTabDura
    Gui, Add, Text, xm+2 ym+61 w36 h31 +BackgroundTrans gTabSP
    Gui, Add, Text, xm+2 ym+92 w36 h31 +BackgroundTrans gTabSS
    Gui, Add, Text, xm+2 ym+122 w36 h31 +BackgroundTrans gTabTreadmill
    Gui, Add, Text, xm+2 ym+153 w36 h31 +BackgroundTrans gTabWeight
    Gui, Add, Text, xm+2 ym+183 w36 h31 +BackgroundTrans gTabExtras
    Gui, Add, Text, xm+2 ym+244 w36 h31 +BackgroundTrans gTabSettings
Return

ShowWindow:
    UI_Fit(MainHwnd)
    If (!AutoMode and BackAfter = "")
        Gui, Show, w480 h300
    If (!AutoMode and BackAfter = "")
        FrontSoon()
    WinSet, Region, 0-0 R6-6 w480 h300
    UP_Start("macro", Version)
    GuiControl,, m39, % UP.auto
    Notify("Successfully Loaded Macro")Notify("Started at " A_Hour ":" A_Min ":" A_Sec)
    If (AutoMode)
        SetTimer, % "AutoStart", -10 ; in the paid part
    Else If (BackAfter != "")
        SetTimer, RestartAsk, -10
Return

; ------------------------------------------------------------
; Moving and closing
; ------------------------------------------------------------

Move:
    PostMessage, 0xA1, 2
Return

GuiMini:
    MiniWindow(MainHwnd)
Return

GuiClose:
    If (RD_Stay())
        Return
    SaveBoxes()
    ExitApp
Return

; ------------------------------------------------------------
; Nothing stays selected
; ------------------------------------------------------------

; A click next to a box: it is not active anymore, so nothing can be typed in it
ClickedAway(wParam, lParam, msg, hwnd) {
    global MainHwnd
    If (DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr") != MainHwnd)
        Return

    WinGetClass, clicked, ahk_id %hwnd%
    If clicked not in Edit,Button,ComboBox,msctls_updown32
        DropFocus()
}

; A button or checkbox was clicked, this comes before its label runs. 8 = a list closed: with the focus its text has a dotted
; box around it. A moment later, so the list has its choice first
ButtonClicked(wParam, lParam, msg, hwnd) {
    global MainHwnd, OpenTab
    If (hwnd = MainHwnd and lParam and !(wParam >> 16))
        DropFocus()
    Else If (lParam and wParam >> 16 = 8)
        SetTimer, DropFocus, -1
    Else If (lParam and wParam >> 16 = 0x200 and OpenTab = "PL") ; left a number box in the plan
        SetTimer, PlanFill, -1
    Else If (lParam and wParam >> 16 = 0x200 and OpenTab = "S") ; left the webhook or the user ID box
        SetTimer, SaveBoxes, -1
}

; The version text gets the focus, that can not be seen
DropFocus() {
    global MainHwnd, NoFocusHwnd
    If (DllCall("GetActiveWindow", "Ptr") != MainHwnd)
        Return

    had := DllCall("SetFocus", "Ptr", NoFocusHwnd, "Ptr")
    WinGetClass, was, ahk_id %had%
    ControlGet, style, Style,,, ahk_id %had%
    If (was = "Button" and (style & 0xF) = 1) ; Windows keeps the thick border of the last button
        SendMessage, 0xF4, 0, 1,, ahk_id %had%
}

; ------------------------------------------------------------
; Links
; ------------------------------------------------------------

LinkCursor(wParam) {
    global PlanGrips
    If (PlanGrips.HasKey(wParam)) { ; up and down arrows
        DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32645, "Ptr"))
        Return true
    }

    global TestHwnd, Testing, VideosHwnd, ShotsHwnd, GetKeyHwnd, ChangeKeyHwnd, PlanLinkHwnd, PlanAddHwnd, LogsHwnd, MoneyHelpHwnd
    If ((wParam != TestHwnd or Testing) and wParam != VideosHwnd and wParam != ShotsHwnd and wParam != GetKeyHwnd and wParam != ChangeKeyHwnd and wParam != PlanLinkHwnd and wParam != PlanAddHwnd and wParam != LogsHwnd and wParam != MoneyHelpHwnd)
        Return
    DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32649, "Ptr"))
    Return true
}
