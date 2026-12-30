; ============================================================
; cook/window/frame.ahk
; The window: the frame, the icons on the left, its pages, moving and closing it.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Building it
; ------------------------------------------------------------

BuildWindow:
    Gui, +AlwaysOnTop -DPIScale -Caption +LastFound +HwndMainHwnd +E0x2000000 ; the number: Windows shows the picture only when it is finished
    Gui, Font, cBlack s12 Bold, Consolas

    ; made before the drag bar, so they are on top of it and get the clicks
    Gui, Add, Text, x424 y6 w24 h20 Center gMini HwndMiniHwnd, % Chr(0x2014)
    MiniSetup(MiniHwnd)
    Gui, Add, Text, x450 y6 w24 h20 Center gGuiClose, X
    Gui, Font, s8 Norm
    Gui, Add, Picture, x27 y9 gTabHome, assets\logos\cook\logo_small.png
    Gui, Add, Text, x15 y4 w40 h26 +BackgroundTrans gTabHome
    Gui, Add, Text, x15 y10 w450 h20 +BackgroundTrans Center gMove HwndNoFocusHwnd, Version: %Version%

    ; a new page = one more icon 32 lower, and this box 32 higher
    Gui, Add, GroupBox, x15 y30 w40 h82
    Gui, Add, GroupBox, x65 y30 w401 h260 vTitle
    Gui, Add, Picture, x23 y46, assets\icons\tabs\cook.png
    Gui, Add, Picture, x22 y78 w26 h26, assets\icons\tabs\settings.png
    Gui, Add, Text, x17 y43 w36 h32 +BackgroundTrans gTabCook
    Gui, Add, Text, x17 y75 w36 h32 +BackgroundTrans gTabSettings
Return

ShowWindow:
    UI_Fit(MainHwnd)
    Gui, Show, w480 h300, Kiyoko's AutoCook
    FrontSoon()
    WinSet, Region, 0-0 R6-6 w480 h300, ahk_id %MainHwnd%
    UP_Start("cook", Version)
    GuiControl, 1:, UpBox, % UP.auto
    Notify("Started at " A_Hour ":" A_Min ":" A_Sec)
Return

; ------------------------------------------------------------
; Pages
; ------------------------------------------------------------

ShowPage(name) {
    static titles := {Home: Chr(0x1F3E1) " Home", Cook: Chr(0x1F373) " Cook", Ingredients: Chr(0x1F955) " Ingredients", Can: Chr(0x1F373) " What can I cook?", Settings: Chr(0x2699) " Settings"}
    If (name = Page)
        Return
    Page := name, HoldDraw()
    GuiControl, 1:, Title, % titles[name]
    For p, list in Pages
        For _, c in list
            GuiControl, % p = name ? "1:Show" : "1:Hide", %c%
    DrawNow(), DropFocus()
}

; The version text gets the focus, that can not be seen. Else Windows draws a dotted box around the last button
DropFocus() {
    global MainHwnd, NoFocusHwnd
    If (DllCall("GetActiveWindow", "Ptr") = MainHwnd)
        DllCall("SetFocus", "Ptr", NoFocusHwnd)
}

; ------------------------------------------------------------
; Moving and closing
; ------------------------------------------------------------

Move:
    PostMessage, 0xA1, 2
Return

Mini:
    MiniWindow(MainHwnd)
Return

GuiEscape:
Return

GuiClose:
ExitApp
