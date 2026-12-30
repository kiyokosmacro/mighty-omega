; ============================================================
; pvp/window/frame.ahk
; The window: the frame, the icons on the left, moving and closing it.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Building it
; ------------------------------------------------------------

BuildWindow:
    OnMessage(0x111, "ListClosed")

    Gui, +AlwaysOnTop -DPIScale -Caption +Border +HwndMainHwnd +E0x2000000 ; the number: Windows shows the picture only when it is finished

    ; the same look as Kiyoko's Macro: pages on the left, the box on the right
    ; from left to right, two in a row, the window is wide from the second one on. 4 rows fit, from the 9th macro on there is a scrollbar
    WindowW := Macros.Length() > 1 ? 667 : 380, WindowH := 232
    Middle := (WindowW + 51) // 2 ; of the box on the right
    Gui, Font, cBlack s12 Bold, Consolas
    Gui, Add, Text, % "x" WindowW - 56 " y6 w24 h20 Center gMini HwndMiniHwnd", % Chr(0x2014)
    MiniSetup(MiniHwnd)
    Gui, Add, Text, % "x" WindowW - 30 " y6 w24 h20 Center gCloseWindow", X
    Gui, Font, s8 Norm
    Gui, Add, Picture, x27 y9 gTabHome, % Logos "logo_small.png"
    Gui, Add, Text, x15 y4 w40 h26 +BackgroundTrans gTabHome
    Gui, Add, Text, x0 y0 w%WindowW% h30 +BackgroundTrans gDrag

    ; "Version: 1.0.0 | OFF" together in the middle of the window, one letter is 6 wide
    Left := WindowW // 2 - (StrLen(Version) + 15) * 3
    Gui, Add, Text, % "x" Left " y10 w" (StrLen(Version) + 11) * 6 " h16 +BackgroundTrans", Version: %Version% |
    Gui, Font, Bold c808080
    Gui, Add, Text, % "x" Left + (StrLen(Version) + 12) * 6 " y10 w46 h16 vStatus", OFF
    Gui, Font, Norm cBlack

    ; a new page = one more icon 32 lower, and this box 32 higher
    Gui, Add, GroupBox, x15 y30 w40 h82
    Gui, Add, GroupBox, % "x65 y30 w" WindowW - 79 " h" WindowH - 40 " vTitle"
    Gui, Add, Picture, x23 y46, % Icons "tabs\macros.png"
    Gui, Add, Picture, x22 y78 w26 h26, % Icons "tabs\settings.png"
    Gui, Add, Text, x17 y43 w36 h32 +BackgroundTrans gTabMacros
    Gui, Add, Text, x17 y75 w36 h32 +BackgroundTrans gTabSettings
Return

ShowWindow:
    UI_Fit(MainHwnd)
    CheckTraining()
    ShowState()
    SetTimer, CheckTraining, 300
    If (A_Args[1] != "/tray" and InTray != 1) ; started with Windows, or Start in tray: only the icon next to the clock
        Gui, Show, w%WindowW% h%WindowH%, Kiyoko's PvP
    Else
        Gui, Show, Hide w%WindowW% h%WindowH%, Kiyoko's PvP
    FrontSoon()
    UP_Start("pvp", Version)
    GuiControl, 1:, UpBox, % UP.auto
Return

; ------------------------------------------------------------
; Moving and closing
; ------------------------------------------------------------

Drag:
    PostMessage, 0xA1, 2
Return

Mini:
    MiniWindow(MainHwnd)
Return

GuiEscape:
Return

GuiClose:

CloseWindow:
    If (ToTray = 1)
        Gui, 1:Hide
    Else
        ExitApp
Return
