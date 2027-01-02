; ============================================================
; macro/trainings/striking-power/training.ahk
; Striking Power: runs in place, punches the bag, eats and drinks.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

SP:
    If (!AllChosen("SP2", "SP4", "SP8", "SP10", "SP12") or !OpenRoblox())
        Return

    Gui, Submit, Hide
    Gui, Destroy
    SP6 := FatigueValue(SP6)
    CheckVars([SP2, SP4, SP6 "", SP8, SP10, SP12, 20, "Yes"], "StrikePower")
    AutoWalk := false
    NeedStyle := true, AutoRow := 3

SPStart: ; the Auto tab comes in here
    KeyK(false) ; K does nothing while a box is open
    ; Auto never asks about weights or the vest, the in-game macro puts them on by itself
    PutWeights := AutoWalk ? false : AskGear("Do you want to put your limb weights on?", "No weights") = "on"
    if !WinExist("Ahk_exe RobloxPlayerBeta.exe") {
        MsgBox,,Kiyoko's Mighty Omega Macro,Roblox not active,3
        ExitApp
    }

    Again := "Stand in front of the punching bag and put your style on slot 1, then press K."
    If (AutoWalk)
        Again := "This needs the paid in-game macro. " (PlanIntro = "" ? "It keeps training until you stop it." : PlanIntro) "`n`n" (NeedStyle ? "Put your style on slot 1, then press K." : "Press K to start.")

    CoordMode, Mouse, Screen

    StyleAsked := false

    Loop,
    {
        If (AutoOpened) { ; Auto opened the game by itself, so it starts without K
            AutoOpened := false, KWait := false
            KeyK(true)
            WH_Hello(), TrayIcon(true)

            Loop, 10 ; right after joining the slots can need a moment
            {
                Sleep, 1000
                CanStart := HUD_CanSee(), StyleLook := INV_Look()
                If (CanStart and NeedStyle)
                    CanStart := IsObject(StyleLook) and !NoStyle(StyleLook)
            } Until (CanStart)
            If (CanStart)
                Break

            StyleAsked := true, Again := NeedStyle ? "Can not see your style on slot 1. Put it there, then press K." : "Can not read your HP and stamina. Look at the game, then press K."
            Ping(Again)
        }

        KeyK(false)
        MsgBox, 262208, Kiyoko's Mighty Omega Macro, %Again%
        KeyK(true)
        Notify("Press on K to continue")
        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Gosub, WaitForK
        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Sleep, 500
        StyleLook := INV_Look()
        If (!NeedStyle or !NoStyle(StyleLook, StyleAsked)) ; before anything is moved or equipped
            Break

        StyleAsked := true, Again := StyleLook.slots[1].label ? "There is food on slot 1. Put your style there, then press K." : "Can not see your style on slot 1.`n`nIs it there? Then just press K again."
    }

    EatAt := EatAtNumber() ; hunger % to eat at

    Notify("Stopping at " SP6 "% body fatigue")
    FoodSlot := 2, ScalarFails := 0, ScalarCheck := 0, FatigueNeed := 0.1 ; slot 1 = combat

    ; without shift lock he punches where he looks, wherever the click is. So only a spot without buttons
    Win := HUD_Client(HUD_Window()), BagX := Round(Win.w * 0.125), BagY := Round(Win.h * 0.8)
    StyleSig := IsObject(StyleLook) ? StyleLook.slots[1].sig : "" ; how the name of the style looks, to find it again

    If (AutoWalk) {
        If (AutoRow != 3)
            Gosub, % "AutoTrain" ; only comes back when a plan goes on with SP
        Gosub, % "AutoToBag"
    }

    If (PutWeights)
        LimbWeights() ; first, they give more striking power
    Setup := INV_SlotsReady(SP4 = "Food + Scalar" ? "Scalar" : "")
    If (!Setup) { ; only open the inventory when something is missing or in the way
        Notify("Setting up your slots")
        Setup := INV_FillSlots(SP4 = "Food + Scalar" ? "Scalar" : "")
    }

    If (Setup) {
        FoodSlot := Setup.first
        Notify("Slots with food: " Setup.food)
        If (SP4 = "Food + Scalar") and (!Setup.drink) {
            Without("No scalar found, continuing without it.")
            SP4 := "Food"
        }
    } else {
        Notify("Could not set up the slots")
    }

    If (AutoWalk)
        AU_Log("slots are ready")
    StyleFails := 0, EatFails := 0, RhythmFails := 0, RhythmDue := true, RhythmPeak := 0, OldRun := false, SPNoHit := 0
    Gosub, SPEquip
    Sleep, 800
    If (!SPReady())
        Ping("Could not turn shift lock off. Turn it off yourself.")
    PeakHP := 0, HPAlert := false
    global recordingtype := SP12
    ClipNote()
    Tagfunc := Func("Tag").Bind(SP10)
    SetTimer, %Tagfunc%, 300
    If (AutoWalk)
        Gosub, % "AutoGuardEnd"

    Loop,
    {
        If (AutoWalk and Func("AU_Lost").Call(HudLost != 0)) ; it opens the game again
            Gosub, % "AutoToBag"
        if (GameNow := HUD_Window()) {
            WinActivate, ahk_id %GameNow%
        } else {
            StopMacro("Roblox is closed.")
        }

        If (AutoWalk and AutoBack) { ; he was attacked, the combat tag is gone
            AutoBack := false
            Gosub, % "AutoSwitch"
            Gosub, % "AutoToBag"
        }

        ; stop running at this stamina %, same spots the old pixel checks used
        Switch SP8 {
            case "Super Fast" : StamStop := 44
            case "Fast"       : StamStop := 53
            case "Medium"     : StamStop := 61
            case "Slow"       : StamStop := 70
        }

        hud := HUD_Read()

        If (hud.stam = "") {
            Notify("Can not see the stamina bar")
            If (!HudLost)
                HudLost := A_TickCount
            If (A_TickCount - HudLost > 30000) {
                Ping("Can not see the stamina bar for 30 seconds.")
                HudLost := A_TickCount + 270000 ; ping again after 5 minutes
            }

            Sleep, 500
            Continue
        }

        HudLost := 0

        If (hud.hp != "") { ; SP does not resize, so the combat tag image can not be used
            PeakHP := Max(PeakHP, hud.hp)
            If (PeakHP - hud.hp >= 10) and (!HPAlert) {
                HPAlert := true
                Sleep, 1000 ; an attack has its own message, Tag sees it in that time
                If (!AutoBack and !InCombat())
                    Ping("You are losing HP (" Round(hud.hp) " percent left).")
            } else If (PeakHP - hud.hp <= 2) {
                HPAlert := false
            }
        }

        If (SPFatigueHit(SP6)) {
            Gosub, SPFatigueStop
            Continue ; only the Auto tab comes back from there
        }

        ; needs first: scalar and food always go before running or punching
        If (SP4 = "Food + Scalar") and (A_TickCount - ScalarCheck > 5000) {
            ScalarCheck := A_TickCount

            If (HUD_HasStatus("Scalar") = 0) {
                Sleep, 700 ; look twice, the icon may blink
                If (HUD_HasStatus("Scalar") = 0) {
                    Gosub, SPDrinkScalar
                    Continue
                }
            }
        }

        If (hud.hunger != "") and (hud.hunger <= EatAt) {
            HUD_ShiftLock(false)
            Gosub, SPSlotEat
            WH_Status("", true) ; the new picture takes the place of the old one, no new message
            RhythmDue := true
            SPReady()
            Timer := A_TickCount, CheckTimer := A_TickCount
            Continue ; look at stamina and hunger again before doing anything
        }

        Gosub, SPEquip ; does nothing when the style is already on

        If (hud.stam >= 80) { ; too high to hit, run in place until it is low again
            RunFrom := hud.stam
            Notify("Stamina " Round(RunFrom) "%, running")
            If (AutoWalk)
                AU_Log("running, stamina " Round(RunFrom))
            Sleep, 1000
            Gosub, RunStart
            RunTimer := A_TickCount, StamSeen := RunTimer, RunTries := 1, RunPeak := "", RunFell := false
            If (SP2 = "Rhythm")
                Message("Running in place, then punching")

            Loop,
            {
                Sleep, 100
                If (AutoBack) ; he was attacked and runs already
                    Break

                If (!RunOn) { ; K let go of the keys, now it goes on
                    Gosub, RunStart
                    stam := HUD_Read().stam
                    RunTimer := A_TickCount, StamSeen := RunTimer, RunFrom := stam = "" ? RunFrom : stam, RunPeak := "", RunFell := false
                }

                If (SPFatigueHit(SP6)) {
                    Gosub, SPFatigueStop
                    Break
                }

                stam := HUD_Read().stam
                If (stam != "")
                    StamSeen := A_TickCount
                If !WinExist("ahk_exe RobloxPlayerBeta.exe") or (A_TickCount - Max(StamSeen, RunTimer) > 2000) { ; closed, or the server restarts: let go, the start of the round does the rest
                    Gosub, RunStop
                    Break
                }

                If (stam != "") and (stam <= StamStop) {
                    Gosub, RunStop
                    RhythmDue := true
                    Timer := A_TickCount, CheckTimer := A_TickCount
                    Break
                }

                ; the game sometimes misses the start, mostly the first one. A full bar needs up to 2.5s until it goes down
                If (stam != "") {
                    RunPeak := RunPeak = "" ? stam : Max(RunPeak, stam)
                    If (stam <= RunPeak - 0.5)
                        RunFell := true
                }

                If (!RunFell and stam != "" and RunTries < 3 and A_TickCount - RunTimer > 4000) {
                    RunTries++, OldRun := !OldRun
                    Notify("The run did not start, trying again")
                    If (AutoWalk)
                        AU_Log("the run did not start, try " RunTries)
                    Gosub, RunStop
                    Sleep, 150
                    Gosub, RunStart
                    RunTimer := A_TickCount, StamSeen := RunTimer, RunPeak := ""
                    Continue
                }

                ; still not lower after 7s, 60s = something is wrong
                If (A_TickCount - RunTimer > 7000 and stam >= RunFrom - 2) or (A_TickCount - RunTimer > 60000) {
                    If (stam >= RunFrom - 2) { ; he only stood there: start the other way next time
                        OldRun := !OldRun
                        Notify("The run did not start, trying again")
                    }

                    Gosub, RunStop
                    Break
                }
            }
        } else {
            Notify("Stamina: " Round(hud.stam) "%")
            IniRead, allowed, %SetFile%, Additional_Settings, SPFreeze
            If (allowed = "ERROR") or (!allowed) {
                IniWrite, "false", %SetFile%, Additional_Settings, SPFreeze
            }

            If (A_TickCount - CheckTimer > 300000) and (allowed = "true") { ; 5 Minute
                ; Inf Stam
                Notify("Stam Freeze")
                StopMacro("Your Stamina Is Freezing / Been Hitting for over 5 Minute Straight Without Reset Stamina / Choose a better stamina regen that works for ur stamina", SP10)
            }

            Gosub, SPRhythm
            If (SPPunch(5000, SP6)) { ; true = body fatigue reached
                Gosub, SPFatigueStop
                Continue
            }

            If (!HUD_Front() or AutoBack)
                Continue

            If (SPNoHit) {
                Gosub, SPMissed
                Continue
            }

            now := HUD_Read()
            If (now.stam != "")
                hud := now
            If (hud.stam <= 12) {
                Sleep, 8000
                hud := HUD_Read()
            }

            If (hud.stam != "") and (hud.stam <= StamStop) {
                Timer := A_TickCount
            } else {
                CheckTimer := A_TickCount
            }

            If (hud.stam != "") and (hud.stam <= 5) {
                Switch SP8 {
                    case "Super Fast"     : Sleep, 5000
                    case "Fast"     : Sleep, 6000
                    case "Medium"   : Sleep, 7000
                    case "Slow"     : Sleep, 8000
                }
            }
        }
}
Return

SPFatigueStop:
    SendInput, % sw("w", "up")sw("s", "up")
    RunOn := false
    If (!AutoWalk)
        StopMacro(FatigueText(), SP10)
    SetTimer, %Tagfunc%, Off ; the in-game macro has the controls now
    If (FatigueStuck) {
        Tell(FatigueStuck = "fell" ? "You are not at the bag anymore, going back" : "The bag gives no body fatigue, going to a bag again")
        Func("AU_Log").Call((FatigueStuck = "fell" ? "body fatigue goes down, " : "no body fatigue, ") Round(SPFatigueNow, 2))
    } else {
        AutoCount++
        SessionNews()
        Gosub, % "AutoBed"
    }

    Gosub, % "AutoToBag"
Return

; ------------------------------------------------------------
; Style
; ------------------------------------------------------------
