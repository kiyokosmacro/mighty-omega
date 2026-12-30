; ============================================================
; macro/pages/main/home.ahk
; The Home page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildHome:
    ; Home, everything in the middle of the box
    Gui, Add, Picture, x232 y72 vho1, assets\logos\macro\logo_home.png
    Gui, Font, s10
    Gui, Add, Text, x75 y130 w392 h18 Center vho2, Thanks for using
    Gui, Font, s13 Bold
    Gui, Add, Text, x75 y149 w392 h24 Center vho3, Kiyoko's Mighty Omega Macro
    Gui, Font, s8 Norm
    Gui, Add, Picture, x209 y196 vho4 gOpenDiscord, assets\icons\links\discord.png
    Gui, Add, Text, x191 y234 w70 h16 Center vho5 gOpenDiscord, Discord
    Gui, Add, Picture, x299 y196 vho6 gOpenGithub, assets\icons\links\github.png
    Gui, Add, Text, x281 y234 w70 h16 Center vho7 gOpenGithub, GitHub
Return

TabHome:
    If (OpenTab = "Home") ; it is open already
        Return
    OpenTab := "Home"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F3E1) " Home"
    HideOthers("Home")
    ShowTab("Home")
    DrawNow()
    Notify("Displaying Home Tab")
Return

OpenDiscord:
    Run, https://discord.gg/wBScGvQdJY
Return

OpenGithub:
    Run, https://github.com/kiyokosmacro/mighty-omega
Return
