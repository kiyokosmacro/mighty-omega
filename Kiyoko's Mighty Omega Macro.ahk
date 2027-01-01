; ============================================================
; Kiyoko's Mighty Omega Macro.ahk
; Starts the macro: loads the settings, then builds the window and opens it.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

#NoEnv
#SingleInstance, force

; ------------------------------------------------------------
; Start
; ------------------------------------------------------------

; these two run right away, all the other files only have labels and functions
#Include %A_ScriptDir%\src\macro\core\start.ahk
#Include %A_ScriptDir%\src\macro\license\server.ahk

Gosub, BuildTray
Gosub, BuildLog
Gosub, CheckWebhook
Gosub, BuildWindow
Gosub, BuildHome
Gosub, BuildAuto
Gosub, BuildPlan
Gosub, BuildMoney
Gosub, BuildTreadmill
Gosub, BuildWeight
Gosub, BuildStrikingPower
Gosub, BuildStrikeSpeed
Gosub, BuildDurability
Gosub, BuildExtras
Gosub, BuildMuscle
Gosub, BuildRun
Gosub, BuildSettings
If (IsLabel("BuildDev")) ; not in the setup
    Gosub, % "BuildDev"
Gosub, LoadChoices
Gosub, ShowWindow
Return

; ------------------------------------------------------------
; Core
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\core\choices.ahk
#Include %A_ScriptDir%\src\macro\core\keys.ahk
#Include %A_ScriptDir%\src\macro\core\training.ahk
#Include %A_ScriptDir%\src\macro\core\fatigue.ahk

; ------------------------------------------------------------
; Window
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\window\frame.ahk
#Include %A_ScriptDir%\src\macro\window\tabs.ahk
#Include %A_ScriptDir%\src\macro\window\tray.ahk
#Include %A_ScriptDir%\src\macro\window\restart.ahk
#Include %A_ScriptDir%\src\macro\window\number-box.ahk

; ------------------------------------------------------------
; Pages
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\pages\main\home.ahk
#Include %A_ScriptDir%\src\macro\pages\main\auto.ahk
#Include %A_ScriptDir%\src\macro\pages\main\plan.ahk
#Include %A_ScriptDir%\src\macro\pages\main\brackets.ahk
#Include %A_ScriptDir%\src\macro\pages\main\settings.ahk

#Include %A_ScriptDir%\src\macro\pages\trainings\striking-power.ahk
#Include %A_ScriptDir%\src\macro\pages\trainings\strike-speed.ahk
#Include %A_ScriptDir%\src\macro\pages\trainings\durability.ahk
#Include %A_ScriptDir%\src\macro\pages\trainings\treadmill.ahk
#Include %A_ScriptDir%\src\macro\pages\trainings\weight.ahk

#Include %A_ScriptDir%\src\macro\pages\extras\menu.ahk
#Include %A_ScriptDir%\src\macro\pages\extras\muscle.ahk
#Include %A_ScriptDir%\src\macro\pages\extras\run.ahk

; ------------------------------------------------------------
; Trainings
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\trainings\striking-power\training.ahk
#Include %A_ScriptDir%\src\macro\trainings\striking-power\punching.ahk
#Include %A_ScriptDir%\src\macro\trainings\striking-power\food.ahk
#Include %A_ScriptDir%\src\macro\trainings\striking-power\style.ahk

#Include %A_ScriptDir%\src\macro\trainings\strike-speed\training.ahk
#Include %A_ScriptDir%\src\macro\trainings\strike-speed\buying.ahk
#Include %A_ScriptDir%\src\macro\trainings\strike-speed\round.ahk
#Include %A_ScriptDir%\src\macro\trainings\strike-speed\hand.ahk

#Include %A_ScriptDir%\src\macro\trainings\durability\training.ahk
#Include %A_ScriptDir%\src\macro\trainings\durability\buying.ahk
#Include %A_ScriptDir%\src\macro\trainings\durability\round.ahk

#Include %A_ScriptDir%\src\macro\trainings\treadmill\training.ahk
#Include %A_ScriptDir%\src\macro\trainings\treadmill\getting-on.ahk
#Include %A_ScriptDir%\src\macro\trainings\treadmill\session.ahk

#Include %A_ScriptDir%\src\macro\trainings\weight\training.ahk

#Include %A_ScriptDir%\src\macro\trainings\extras\muscle.ahk
#Include %A_ScriptDir%\src\macro\trainings\extras\run.ahk

#Include %A_ScriptDir%\src\macro\trainings\shared\slots.ahk
#Include %A_ScriptDir%\src\macro\trainings\shared\food.ahk
#Include %A_ScriptDir%\src\macro\trainings\shared\stamina.ahk
#Include %A_ScriptDir%\src\macro\trainings\shared\gear.ahk

; ------------------------------------------------------------
; Combat
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\combat\attack.ahk
#Include %A_ScriptDir%\src\macro\combat\run-away.ahk
#Include %A_ScriptDir%\src\macro\combat\clip.ahk

; ------------------------------------------------------------
; Reading the game
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\game\screen\capture.ahk
#Include %A_ScriptDir%\src\macro\game\screen\movement.ahk

#Include %A_ScriptDir%\src\macro\game\hud\bars.ahk
#Include %A_ScriptDir%\src\macro\game\hud\fatigue.ahk
#Include %A_ScriptDir%\src\macro\game\hud\status.ahk
#Include %A_ScriptDir%\src\macro\game\hud\combat-tag.ahk
#Include %A_ScriptDir%\src\macro\game\hud\players.ahk

#Include %A_ScriptDir%\src\macro\game\mouse\click.ahk
#Include %A_ScriptDir%\src\macro\game\mouse\shift-lock.ahk

#Include %A_ScriptDir%\src\macro\game\bag\rhythm.ahk
#Include %A_ScriptDir%\src\macro\game\bag\glove.ahk

#Include %A_ScriptDir%\src\macro\game\treadmill\screens.ahk
#Include %A_ScriptDir%\src\macro\game\treadmill\buttons.ahk
#Include %A_ScriptDir%\src\macro\game\treadmill\keys.ahk

; ------------------------------------------------------------
; Slots and bag
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\inventory\read\slots.ahk
#Include %A_ScriptDir%\src\macro\inventory\read\items.ahk
#Include %A_ScriptDir%\src\macro\inventory\read\names.ahk
#Include %A_ScriptDir%\src\macro\inventory\read\raw.ahk

#Include %A_ScriptDir%\src\macro\inventory\move\bag.ahk
#Include %A_ScriptDir%\src\macro\inventory\move\hand.ahk

#Include %A_ScriptDir%\src\macro\inventory\food\eating.ahk
#Include %A_ScriptDir%\src\macro\inventory\food\drinks.ahk

#Include %A_ScriptDir%\src\macro\inventory\setup\ready.ahk
#Include %A_ScriptDir%\src\macro\inventory\setup\fill.ahk
#Include %A_ScriptDir%\src\macro\inventory\setup\style.ahk

#Include %A_ScriptDir%\src\macro\inventory\gear\wear.ahk
#Include %A_ScriptDir%\src\macro\inventory\gear\vest.ahk
#Include %A_ScriptDir%\src\macro\inventory\gear\weights.ahk

; ------------------------------------------------------------
; Discord
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\webhook\messages\status.ahk
#Include %A_ScriptDir%\src\macro\webhook\messages\news.ahk
#Include %A_ScriptDir%\src\macro\webhook\messages\sessions.ahk
#Include %A_ScriptDir%\src\macro\webhook\messages\stats.ahk

#Include %A_ScriptDir%\src\macro\webhook\sending\send.ahk
#Include %A_ScriptDir%\src\macro\webhook\sending\look.ahk
#Include %A_ScriptDir%\src\macro\webhook\sending\pictures.ahk

; ------------------------------------------------------------
; Key and Auto
; ------------------------------------------------------------

#Include %A_ScriptDir%\src\macro\license\auto.ahk
#Include %A_ScriptDir%\src\macro\license\secrets.ahk
#Include %A_ScriptDir%\src\macro\license\crypto.ahk
#Include %A_ScriptDir%\src\macro\license\reader.ahk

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

; ------------------------------------------------------------
; Dev testing, never in the setup. auto.ahk is only on the PC of the owner. Without the files nothing is missing
; ------------------------------------------------------------

#Include *i %A_ScriptDir%\src\macro\dev\testing.ahk
#Include *i %A_ScriptDir%\src\macro\dev\auto.ahk
