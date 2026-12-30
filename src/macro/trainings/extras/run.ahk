; ============================================================
; macro/trainings/extras/run.ahk
; Runs in place: Run + Eat, Run + Starve, Run + Knock and Burn Fat.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The training
; ------------------------------------------------------------

; Runs in place. Run + Eat eats, Run + Starve does not, Burn Fat drinks a Fat Burner when the icon is gone.
; Run + Knock never rests, so he gets knocked. Then it waits for full stamina and starts again
runmacro:
    If (!AllChosen("ru2") or !OpenRoblox())
        Return

    Gui, Submit, Hide
    Gui, Destroy

    RunMode := ru2
    CheckVars([RunMode, 20], "AutoRun")

    Notify("Starting " RunMode)
    global TMOn := false
    T12 := "Do Nothing" ; for the labels it shares with the treadmill
    KeyK(false) ; K does nothing while a box is open
    VestJob := AskGear("Do you want to put your light vest on?", "No vest") = "on" ? "on" : ""
    MsgBox, 262208, Kiyoko's Mighty Omega Macro, Stand where you want to run`, then press K.
    KeyK(true)
    Notify("Press on K to continue")
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Gosub, WaitForK
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Sleep, 300
    EatAt := RunMode = "Run + Eat" ? EatAtNumber() : 0 ; hunger % to eat at

    If (!HUD_ShiftLock(false))
        Ping("Could not turn shift lock off. Turn it off yourself.")
    OnlyDrink := RunMode = "Burn Fat" ? "Fat Burner" : "", DrinkIcon := "Fat Burner", TrainItem := ""
    EatFails := 0, DrinkFails := 0, DrinkCheck := 0, DrinkNow := false, TellEating := false
    VestRestore := true ; the slots are not set up here, so the vest goes back to the inventory right away
    Gosub, ExtraVest
    RunOn := false, OldRun := false, Breathed := false
    Knocked := false, Knocks := 0, KnockLooks := 0

    Loop, ; holds the keys the whole time and only lets go to drink, eat or rest
    {
        If !WinExist("ahk_exe RobloxPlayerBeta.exe") {
            StopMacro("Roblox is closed.")
        }

        If !WinActive("ahk_exe RobloxPlayerBeta.exe") {
            Gosub, RunStop
            WinActivate, ahk_exe RobloxPlayerBeta.exe
            Sleep, 200
        }

        hud := HUD_Read(), hunger := hud.hunger
        Gosub, WTProtein

        If (DrinkNow) {
            Gosub, RunStop
            Gosub, WTDrink
            Continue
        }

        If (EatAt) and (hunger != "") and (hunger <= EatAt) {
            Gosub, RunStop
            Gosub, TMEat
            TellEating := false
            Message("Eating")
            Continue
        }

        If (RunMode = "Run + Knock") {
            KnockLooks := hud.down ? KnockLooks + 1 : 0
            If (Knocked or KnockLooks >= 2) {
                Gosub, RunKnocked
                Continue
            }
        } else If (hud.stam != "") and (hud.stam <= 8) {
            Gosub, RunStop
            Gosub, RunBreath
            Continue
        }

        If (!RunOn) {
            RunWait := 6000, FellAt := A_TickCount, FellStam := hud.stam
            If (!Breathed)
                Notify("Running")
            Breathed := false
            Gosub, RunStart
        } else If (hud.stam != "" and (FellStam = "" or hud.stam < FellStam - 1)) {
            RunWait := 6000, FellAt := A_TickCount, FellStam := hud.stam
        } else If (A_TickCount - FellAt > RunWait) { ; the stamina does not go down: maybe he only walks, so press w twice again
            RunWait := RunMode = "Run + Knock" ? 6000 : Min(RunWait * 2, 30000), FellAt := A_TickCount, FellStam := hud.stam, OldRun := !OldRun ; the other way
            Gosub, RunStop
            Sleep, 100
            Gosub, RunStart
        }

        Sleep, 200
    }
Return

; ------------------------------------------------------------
; Keys and stamina
; ------------------------------------------------------------

; Runs in place: w twice quickly, and s held against it. still = s is down the whole time, so he takes
; no step. The old way taps w alone first, without shift lock that pushed him past the bag
RunKeys(still) {
    If (still) {
        SendInput, % sw("s", "down")sw("w", "down")
        Sleep, 85
        SendInput, % sw("w", "up")sw("w", "down")
    } else {
        SendInput, % sw("w")
        Sleep, 85
        SendInput, % sw("s", "down")sw("w", "down")
    }
}

; Run / Burn Fat keeps the stamina low: 3 seconds, and on when there is a bit again (10 seconds at most)
RunBreath:
    If (!BreathTold)
        Notify("Low stamina, only short rests from now on"), BreathTold := true
    BreathAt := A_TickCount, Breathed := true
    Loop {
        Sleep, 200
        stam := HUD_Read().stam
    } Until (A_TickCount - BreathAt >= 3000 and stam != "" and stam >= 15) or (A_TickCount - BreathAt > 10000)
Return

; On the ground, and after that until the stamina is full or does not go up for 20 seconds
RunKnocked:
    If (!Knocked) {
        Knocked := true, Knocks++
        Gosub, RunStop
        Tell("Knocked " Knocks (Knocks = 1 ? " time" : " times") ", waiting for full stamina")
        StamBest := 0, StamAt := A_TickCount
    }

    If (hud.down or hud.stam = "" or hud.stam > StamBest + 0.5)
        StamBest := hud.down or hud.stam = "" ? 0 : hud.stam, StamAt := A_TickCount
    If (!hud.down and hud.stam != "" and (hud.stam >= 98 or A_TickCount - StamAt > 20000))
        Knocked := false, KnockLooks := 0
    Sleep, 300
Return

RunStart:
    RunOn := true
    RunKeys(!OldRun)
Return

RunStop:
    If (RunOn)
        SendInput, % sw("w", "up")sw("s", "up")sw("left", "up")sw("right", "up")sw("a", "up")sw("d", "up")
    RunOn := false
Return
