; ============================================================
; Kiyoko's PvP.ahk
; Starts Kiyoko's PvP: small macros for fights, on their own. They only do something while Roblox is in front,
; and nothing at all while Kiyoko's Macro is training.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

#NoEnv
#SingleInstance, force
#Persistent
#MaxHotkeysPerInterval 500

; ------------------------------------------------------------
; Start
; ------------------------------------------------------------

; these two run right away, all the other files only have labels and functions
#Include %A_ScriptDir%\src\pvp\macros\list.ahk
#Include %A_ScriptDir%\src\pvp\core\settings.ahk

Gosub, BuildTray
Gosub, BuildWindow
Gosub, BuildHome
Gosub, BuildMacros
Gosub, BuildSettings
ShowPage("Macros")
Gosub, BuildToast
Gosub, BuildKeys
Gosub, ShowWindow
Return

; ------------------------------------------------------------
; Core
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\pvp\core\keys.ahk
#Include %A_ScriptDir%\src\pvp\core\state.ahk
#Include %A_ScriptDir%\src\pvp\core\training.ahk

; ------------------------------------------------------------
; Window
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\pvp\window\pages.ahk
#Include %A_ScriptDir%\src\pvp\window\status-text.ahk
#Include %A_ScriptDir%\src\pvp\window\tray.ahk
#Include %A_ScriptDir%\src\pvp\window\frame.ahk

; ------------------------------------------------------------
; Pages
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\pvp\pages\home.ahk
#Include %A_ScriptDir%\src\pvp\pages\macros.ahk
#Include %A_ScriptDir%\src\pvp\pages\settings.ahk

; ------------------------------------------------------------
; Macros
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\pvp\macros\fast-m1.ahk

; ------------------------------------------------------------
; Shared
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\shared\app\version.ahk

#Include %A_ScriptDir%\src\shared\window\minimize.ahk
#Include %A_ScriptDir%\src\shared\window\front.ahk
#Include %A_ScriptDir%\src\shared\window\scaling.ahk

#Include %A_ScriptDir%\src\shared\update\start.ahk
#Include %A_ScriptDir%\src\shared\update\download.ahk
#Include %A_ScriptDir%\src\shared\update\bar.ahk
#Include %A_ScriptDir%\src\shared\update\install.ahk
