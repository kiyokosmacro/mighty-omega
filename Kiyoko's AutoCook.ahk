; ============================================================
; Kiyoko's AutoCook.ahk
; Starts AutoCook: loads the settings, then builds the window and opens it.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

#NoEnv
#SingleInstance, force
#Persistent

; ------------------------------------------------------------
; Start
; ------------------------------------------------------------

; these two run right away, all the other files only have labels and functions
#Include %A_ScriptDir%\src\cook\core\start.ahk
#Include %A_ScriptDir%\src\cook\cooking\recipes.ahk

Gosub, BuildTray
Gosub, BuildLog
Gosub, BuildWindow
Gosub, BuildHome
Gosub, BuildCook
Gosub, BuildIngredients
Gosub, BuildCan
Gosub, BuildSettings
ShowPage("Cook")
Gosub, ShowWindow
Return

; ------------------------------------------------------------
; Core
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\cook\core\keys.ahk

; ------------------------------------------------------------
; Window
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\cook\window\frame.ahk
#Include %A_ScriptDir%\src\cook\window\tray.ahk

; ------------------------------------------------------------
; Pages
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\cook\pages\home.ahk
#Include %A_ScriptDir%\src\cook\pages\cook.ahk
#Include %A_ScriptDir%\src\cook\pages\ingredients.ahk
#Include %A_ScriptDir%\src\cook\pages\can-cook.ahk
#Include %A_ScriptDir%\src\cook\pages\settings.ahk

; ------------------------------------------------------------
; Cooking
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\cook\cooking\loop.ahk
#Include %A_ScriptDir%\src\cook\cooking\slots.ahk
#Include %A_ScriptDir%\src\cook\cooking\names.ahk
#Include %A_ScriptDir%\src\cook\cooking\stock.ahk

; ------------------------------------------------------------
; Reading the game, the same code as in Kiyoko's Macro
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\game\screen\capture.ahk
#Include %A_ScriptDir%\src\macro\game\mouse\click.ahk
#Include %A_ScriptDir%\src\macro\game\mouse\shift-lock.ahk

#Include %A_ScriptDir%\src\macro\inventory\read\slots.ahk
#Include %A_ScriptDir%\src\macro\inventory\read\items.ahk
#Include %A_ScriptDir%\src\macro\inventory\read\names.ahk
#Include %A_ScriptDir%\src\macro\inventory\read\raw.ahk
#Include %A_ScriptDir%\src\macro\inventory\read\number.ahk

#Include %A_ScriptDir%\src\macro\inventory\move\bag.ahk
#Include %A_ScriptDir%\src\macro\inventory\move\hand.ahk

; ------------------------------------------------------------
; Shared
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\shared\app\version.ahk
#Include %A_ScriptDir%\src\shared\app\drawing.ahk
#Include %A_ScriptDir%\src\shared\app\log.ahk
#Include %A_ScriptDir%\src\shared\app\press.ahk
#Include %A_ScriptDir%\src\shared\app\one-at-a-time.ahk

#Include %A_ScriptDir%\src\shared\window\minimize.ahk
#Include %A_ScriptDir%\src\shared\window\front.ahk
#Include %A_ScriptDir%\src\shared\window\scaling.ahk

#Include %A_ScriptDir%\src\shared\update\start.ahk
#Include %A_ScriptDir%\src\shared\update\download.ahk
#Include %A_ScriptDir%\src\shared\update\bar.ahk
#Include %A_ScriptDir%\src\shared\update\install.ahk
