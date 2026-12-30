; ============================================================
; cook/pages/home.ahk
; The Home page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildHome:
    Gui, Add, Picture, x245 y72 vHome1, assets\logos\cook\logo_home.png
    Gui, Font, s10
    Gui, Add, Text, x70 y130 w392 h18 Center vHome2, Thanks for using
    Gui, Font, s13 Bold
    Gui, Add, Text, x70 y149 w392 h24 Center vHome3, Kiyoko's AutoCook
    Gui, Font, s8 Norm
    Gui, Add, Picture, x204 y196 vHome4 gOpenDiscord, assets\icons\links\discord.png
    Gui, Add, Text, x186 y234 w70 h16 Center vHome5 gOpenDiscord, Discord
    Gui, Add, Picture, x294 y196 vHome6 gOpenGithub, assets\icons\links\github.png
    Gui, Add, Text, x276 y234 w70 h16 Center vHome7 gOpenGithub, GitHub
    Loop, 7
        Pages.Home.Push("Home" A_Index)
Return

TabHome:
    ShowPage("Home")
Return

OpenDiscord:
    Run, https://discord.gg/wBScGvQdJY
Return

OpenGithub:
    Run, https://github.com/kiyokosmacro/mighty-omega
Return
