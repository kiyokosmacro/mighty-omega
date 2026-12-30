; ============================================================
; pvp/pages/home.ahk
; The Home page.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildHome:
    ; Home
    Gui, Add, Picture, % "x" Middle - 21 " y52 vHome1", % Logos "logo_home.png"
    Gui, Font, s10
    Gui, Add, Text, % "x" Middle - 145 " y102 w290 h18 Center vHome2", Thanks for using
    Gui, Font, s13 Bold
    Gui, Add, Text, % "x" Middle - 145 " y119 w290 h24 Center vHome3", Kiyoko's PvP Macro
    Gui, Font, s8 Norm
    Gui, Add, Picture, % "x" Middle - 62 " y150 vHome4 gOpenDiscord", % Icons "links\discord.png"
    Gui, Add, Text, % "x" Middle - 80 " y187 w70 h16 Center vHome5 gOpenDiscord", Discord
    Gui, Add, Picture, % "x" Middle + 28 " y150 vHome6 gOpenGithub", % Icons "links\github.png"
    Gui, Add, Text, % "x" Middle + 10 " y187 w70 h16 Center vHome7 gOpenGithub", GitHub
    Loop, 7
        Pages.Home.Push("Home" A_Index)
Return

; The window
TabHome:
    ShowPage("Home")
Return

OpenDiscord:
    Run, https://discord.gg/wBScGvQdJY
Return

OpenGithub:
    Run, https://github.com/kiyokosmacro/mighty-omega
Return
