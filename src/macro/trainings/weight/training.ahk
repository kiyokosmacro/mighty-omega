; ============================================================
; macro/trainings/weight/training.ahk
; Weight: picks the barbell and clicks the circles. The bench works like the treadmill.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; The bench has the same kind of screens as the treadmill, so it uses the TM functions and labels
Weight:
    If (!AllChosen("W2", "W4", "W8", "W10", "W12") or !OpenRoblox())
        Return

    Notify("Starting Weights")
    Gui, Submit, Hide
    Gui, Destroy

    W6 := FatigueValue(W6)
    CheckVars([W2, W4, W6 "", W8, W10, W12, 20], "Weight")

    global TMOn := false
    T8 := W6, T12 := W10 ; for the labels it shares with the treadmill
    KeyK(false) ; K does nothing while a box is open
    VestJob := AskGear("Do you want to put your light vest on?", "No vest") = "on" ? "on" : ""
    MsgBox, 262208, Kiyoko's Mighty Omega Macro, Stand in front of the bench`, then press K.
    KeyK(true)
    Notify("Press on K to continue")
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Gosub, WaitForK
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Sleep, 300
    EatAt := EatAtNumber() ; hunger % to eat at

    Notify("Stopping at " W6 "% body fatigue")
    If (!HUD_ShiftLock(false))
        Ping("Could not turn shift lock off. Turn it off yourself.")
    global recordingtype := W12
    ClipNote()
    Tagfunc := Func("Tag").Bind(W10)
    SetTimer, %Tagfunc%, 300
    PickFails := 0, OnlyDrink := W4 = "Food + Protein" ? "Protein Shake" : "", DrinkIcon := "Protein", TrainItem := ""
    BenchRest := {"High 1k+": 4, "Medium 600-1k": 8, "Low >600": 12}[W8]
    TopLevel := W2 = "All" ? 6 : W2, LevelTry := TopLevel
    NeedSetup := true, OffSince := 0, OffWait := 1500, LeftAt := 0, GetOnWay := "middle", BenchRound := 0, EatFails := 0, DrinkFails := 0, DrinkCheck := 0, DrinkNow := false
    LevelFails := 0, StartFails := 0, HandFails := 0, LeaveFails := 0, HungerLost := 0, BetweenTold := false, TellEating := false, HungryNow := false, StamAt := 0, StamBest := 0

    Loop,
    {
        If !WinExist("ahk_exe RobloxPlayerBeta.exe") {
            StopMacro("Roblox is closed.")
        }

        WinActivate, ahk_exe RobloxPlayerBeta.exe
        View := TM_Look()
        If (View.state != "")
            OffSince := 0, BetweenTold := false, TMOn := true

        If (View.state = "level") {
            HandFails := 0
            View.levels := TM_Levels(View, 6)

            If (!View.levels) { ; not all of them are there, and it is not clear which one is missing
                If (++LevelFails = 15)
                    TM_Picture("no_level")
                If (LevelFails >= 40)
                    StopMacro("Can not see all 6 barbells. Something covers them.", W10)
                Sleep, 200
                Continue
            }

            If (SPFatigueHit(W6))
                Gosub, TMFatigueStop
            hud := HUD_Read(), hunger := hud.hunger, HungerLost := hunger = "" ? HungerLost + 1 : 0
            If (HungerLost = 3)
                Ping("Can not see your hunger bar, so the macro does not eat.")
            Gosub, WTProtein

            If (VestJob != "") or (DrinkNow) or (hunger != "" and hunger <= EatAt) { ; the only reasons to get off
                Notify("Leaving the bench to " (VestJob != "" ? "put the light vest on" : DrinkNow ? "drink protein" : "eat"))
                If (TM_Leave()) {
                    LeaveFails := 0, LeftAt := A_TickCount, OffWait := 0
                } else If (++LeaveFails >= 3) {
                    StopMacro("Can not leave the bench.", W10)
                }

                Continue
            }

            If (TellEating) {
                TellEating := false
                Message("Eating")
                Continue
            }

            ; wait here for full stamina. Not forever, when it stops going up
            If (hud.stam != "" and hud.stam < 97) {
                If (!StamAt or hud.stam > StamBest + 0.5 or hud.stam < StamBest - 5) {
                    If (!StamAt) {
                        Notify("Waiting for full stamina, now " Round(hud.stam) "%")
                        TM_Log("waiting for stamina, now " Round(hud.stam))
                    }

                    StamBest := hud.stam, StamAt := A_TickCount
                }

                If (A_TickCount - StamAt < 20000) {
                    Sleep, 200
                    Continue
                }
            }

            StamAt := 0, Level := LevelTry
            While (Level > 0 and !View.levels[Level].ok) ; red number = you can not do it yet
                Level--
            If (!Level) {
                StopMacro("There is no barbell you can use yet.", W10)
            }

            Notify("Clicking barbell " Level (Level < TopLevel ? ", the ones above it do not work" : ""))
            TM_Log("click barbell " Level ", stamina " Round(hud.stam))
            TM_Click(View.levels[Level])
            If (TM_WaitGone("level") != "level") {
                LevelFails := 0, PickFails := 0
            } else {
                TM_Log("barbell " Level " did nothing")
                If (W2 = "All" ? Level = 1 : ++PickFails >= 3) ; All: every barbell once
                    StopMacro(W2 = "All" ? "No barbell works. Check if you have enough money and upper body muscle." : "Can not pick barbell " Level ". Check if you have enough money and upper body muscle.", W10)
                If (W2 = "All")
                    LevelTry := Level - 1
            }
        } else If (View.state = "start" or View.state = "run") {
            If (View.state = "start") {
                Notify("Clicking the green hand")
                TM_Click(View.hand)
            }

            Result := TM_Run(W6, BenchRest, true)
            Notify("Round ended: " Result.why ", circles " Result.keys)
            TM_Log("round ended: " Result.why ", circles " Result.keys)
            If (Result.why = "body fatigue")
                Gosub, TMFatigueStop
            OffWait := Result.why = "ended" ? 0 : 4000 ; ended = the game put him off, so get back on right away

            If (Result.why = "did not start") {
                If (++StartFails >= 4) {
                    StopMacro("The weights do not start.", W10)
                }

                Continue
            }

            StartFails := 0, BenchRound++
            Notify("Finished Weights #" BenchRound)
        } else {
            If (!OffSince)
                OffSince := A_TickCount

            If (View.leave or A_TickCount - OffSince < OffWait) { ; between two screens
                If (A_TickCount - OffSince > 5000) and (!BetweenTold) {
                    BetweenTold := true, TM_Log("the menu can not be read")
                    TM_Picture("no_menu")
                }

                Sleep, 150
                Continue
            }

            TMOn := false
            If (SPFatigueHit(W6))
                Gosub, TMFatigueStop
            hunger := HUD_Read().hunger

            ; off anyway after a session: eat a bit early, so he does not have to get off again right after
            HungryNow := hunger != "" and hunger <= (BenchRound ? Max(EatAt, Min(EatAt + 6, 88)) : EatAt)

            If (VestJob != "") {
                NeedSetup := true
                Gosub, TMVest
                VestJob := ""
            }

            If (NeedSetup) {
                Gosub, TMSetup ; takes the vest out of the slots again too
                NeedSetup := false
            }

            Gosub, WTProtein
            If (DrinkNow)
                Gosub, WTDrink

            If (HungryNow) {
                Gosub, TMEat
                If (hunger = "" or hunger <= EatAt) ; still hungry: once more, else right back on
                    Continue
            }

            If (A_TickCount - LeftAt < 1500) { ; not back on right after leaving
                Sleep, 150
                Continue
            }

            Notify("Getting on the bench")
            If (TM_GetOn(GetOnWay, 0.821, true)) {
                HandFails := 0, TM_Log("on the bench, " A_TickCount - OffSince " ms after it was seen that he is off")
            } else If (++HandFails >= 3) {
                StopMacro("Can not get on the bench. Stand right in front of it.", W10)
            }
        }
    }
Return
