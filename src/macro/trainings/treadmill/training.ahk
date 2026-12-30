; ============================================================
; macro/trainings/treadmill/training.ahk
; Treadmill: picks the stat and the level and starts the sessions.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

Treadmill:
    If (!AllChosen("T2", "T4", "T6", "T10", "T12", "T14") or !OpenRoblox())
        Return

    Notify("Starting Treadmill")
    Gui, Submit, Hide
    Gui, Destroy

    T8 := FatigueValue(T8)
    CheckVars([T2, T4, T6, T8 "", T10, T12, T14, 20, "Yes"], "Treadmill") ; 20 and Yes keep the places of two boxes that are gone

    global TMOn := false
    KeyK(false) ; K does nothing while a box is open
    VestJob := AskGear("Do you want to put your light vest on?", "No vest") = "on" ? "on" : ""
    MsgBox, 262208, Kiyoko's Mighty Omega Macro, Stand in front of the treadmill`, then press K.
    KeyK(true)
    Notify("Press on K to continue")
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Gosub, WaitForK
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Sleep, 300
    EatAt := EatAtNumber() ; hunger % to eat at

    Notify("Stopping at " T8 "% body fatigue")
    If (!HUD_ShiftLock(false))
        Ping("Could not turn shift lock off. Turn it off yourself.")
    global recordingtype := T14
    ClipNote()
    Tagfunc := Func("Tag").Bind(T12)
    SetTimer, %Tagfunc%, 300
    OnlyDrink := "", TrainItem := "" ; only for the weights, push ups and running
    RestAt := {"High 1k+": 4, "Medium 600-1k": 8, "Low >600": 12}[T10]
    TopLevel := T4 = "All" ? 5 : T4, LevelTry := TopLevel
    NeedSetup := true, OffSince := 0, OffWait := 1500, LeftAt := 0, GetOnWay := "middle", TreadRound := 0, EatFails := 0
    StatFails := 0, PickFails := 0, LevelFails := 0, StartFails := 0, HandFails := 0, LeaveFails := 0, HungerLost := 0, BetweenTold := false, TellEating := false, HungryNow := false, StamAt := 0, StamBest := 0

    Loop,
    {
        If !WinExist("ahk_exe RobloxPlayerBeta.exe") {
            StopMacro("Roblox is closed.")
        }

        WinActivate, ahk_exe RobloxPlayerBeta.exe
        View := TM_Look()
        If (View.state != "")
            OffSince := 0, BetweenTold := false, TMOn := true

        If (View.state = "stat") {
            HandFails := 0
            If (SPFatigueHit(T8))
                Gosub, TMFatigueStop
            hud := HUD_Read(), hunger := hud.hunger, HungerLost := hunger = "" ? HungerLost + 1 : 0
            If (HungerLost = 3)
                Ping("Can not see your hunger bar, so the macro does not eat.")

            If (VestJob != "") or (hunger != "" and hunger <= EatAt) { ; the only reasons to get off: nobody can hit you on the treadmill
                Notify("Leaving the treadmill to " (VestJob != "" ? "put the light vest on" : "eat"))
                If (TM_Leave()) {
                    LeaveFails := 0, LeftAt := A_TickCount, OffWait := 0
                } else If (++LeaveFails >= 3) {
                    StopMacro("Can not leave the treadmill.", T12)
                }

                Continue
            }

            If (TellEating) {
                TellEating := false
                Message("Eating")
                Continue
            }

            ; wait here for full stamina, it is safe on the treadmill. Not forever, when it stops going up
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

            StamAt := 0
            Notify("Clicking " T2)
            TM_Log("click " T2 ", stamina " Round(hud.stam))
            TM_Click(View.stats[T2 = "Stamina" ? 1 : 2])
            If (TM_WaitGone("stat") != "stat") {
                StatFails := 0, LevelTry := TopLevel
            } else If (++StatFails = 2) {
                TM_Picture("no_stat")
            } else If (StatFails >= 5) {
                StopMacro("Can not pick " T2 " on the treadmill. Check if you have enough money.", T12)
            }
        } else If (View.state = "level") {
            View.levels := TM_Levels(View, 5)

            If (!View.levels) { ; not all of them are there, and it is not clear which one is missing
                If (++LevelFails = 15)
                    TM_Picture("no_level")
                If (LevelFails >= 40)
                    StopMacro("Can not see all 5 levels on the treadmill. Something covers them.", T12)
                Sleep, 200
                Continue
            }

            Level := LevelTry
            While (Level > 0 and !View.levels[Level].ok) ; red number = you can not do it yet
                Level--
            If (!Level) {
                StopMacro("There is no level you can do for " T2 ".", T12)
            }

            Notify("Clicking level " Level (Level < TopLevel ? ", the ones above it do not work" : ""))
            TM_Log("click level " Level)
            TM_Click(View.levels[Level])
            If (TM_WaitGone("level") != "level") {
                LevelFails := 0, PickFails := 0
            } else {
                TM_Log("level " Level " did nothing")
                If (T4 = "All" ? Level = 1 : ++PickFails >= 3) ; All: every level once
                    StopMacro(T4 = "All" ? "No level works on the treadmill. Check if you have enough money." : "Can not pick level " Level " on the treadmill. Check if you have enough money.", T12)
                If (T4 = "All")
                    LevelTry := Level - 1
            }
        } else If (View.state = "start" or View.state = "run") {
            If (View.state = "start") {
                Notify("Clicking the green hand")
                TM_Click(View.hand) ; once, the keys come about 3 seconds later
            }

            Result := TM_Run(T8, RestAt)
            Notify("Round ended: " Result.why ", keys " Result.keys)
            TM_Log("round ended: " Result.why ", keys " Result.keys)
            If (Result.why = "body fatigue")
                Gosub, TMFatigueStop
            OffWait := Result.why = "ended" ? 0 : 4000 ; ended = the game put him off, so get back on right away

            If (Result.why = "did not start") {
                If (++StartFails >= 4) {
                    StopMacro("The treadmill does not start.", T12)
                }

                Continue
            }

            StartFails := 0, TreadRound++
            Notify("Finished Tread #" TreadRound)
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
            If (SPFatigueHit(T8))
                Gosub, TMFatigueStop
            hunger := HUD_Read().hunger

            ; off anyway after a session: eat a bit early, so he does not have to get off again right after
            HungryNow := hunger != "" and hunger <= (TreadRound ? Max(EatAt, Min(EatAt + 6, 88)) : EatAt)

            If (VestJob != "") {
                NeedSetup := true
                Gosub, TMVest
                VestJob := ""
                Gosub, TMSetup ; takes the vest out of the slots again
                NeedSetup := false
            }

            If (NeedSetup) and (!TreadRound or HungryNow) { ; between two sessions only when he has to eat anyway
                Gosub, TMSetup
                NeedSetup := false
            }

            If (HungryNow) {
                Gosub, TMEat
                If (hunger = "" or hunger <= EatAt) ; still hungry: once more, else right back on
                    Continue
            }

            If (A_TickCount - LeftAt < 1500) { ; not back on right after leaving
                Sleep, 150
                Continue
            }

            Notify("Getting on the treadmill")
            If (TM_GetOn(GetOnWay)) {
                HandFails := 0, TM_Log("on the treadmill, " A_TickCount - OffSince " ms after it was seen that he is off")
            } else If (++HandFails >= 3) {
                StopMacro("Can not get on the treadmill. Stand right in front of it.", T12)
            }
        }
    }
Return

; ------------------------------------------------------------
; Getting on and off
; ------------------------------------------------------------
