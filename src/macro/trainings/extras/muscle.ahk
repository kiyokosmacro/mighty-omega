; ============================================================
; macro/trainings/extras/muscle.ahk
; Push ups and squats, fast or slow.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Push ups and squats: the item on slot 1, one click = one time. Fast gives strike power or running speed, slow gives muscle
muscle:
    If (!AllChosen("mu2", "mu4", "mu6", "mu10", "mu12") or !OpenRoblox())
        Return

    Notify("Starting Push ups / Squats")
    Gui, Submit, Hide
    Gui, Destroy

    mu8 := FatigueValue(mu8), SpeedText := SubStr(mu4, 1, 4)
    ClickEvery := SpeedText = "Slow" ? 900 : 30 ; milliseconds between two clicks
    CheckVars([mu2, SpeedText, mu6, mu8 "", mu10, mu12, 20], "Muscle")

    global TMOn := false
    T8 := mu8, T12 := mu10 ; for the labels it shares with the treadmill
    KeyK(false) ; K does nothing while a box is open
    VestJob := AskGear("Do you want to put your light vest on?", "No vest") = "on" ? "on" : ""
    MsgBox, 262208, Kiyoko's Mighty Omega Macro, Stand where you want to train`, then press K.
    KeyK(true)
    Notify("Press on K to continue")
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Gosub, WaitForK
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Sleep, 300
    EatAt := EatAtNumber() ; hunger % to eat at

    Notify("Stopping at " mu8 "% body fatigue")
    If (!HUD_ShiftLock(false))
        Ping("Could not turn shift lock off. Turn it off yourself.")
    global recordingtype := mu12
    ClipNote()
    Tagfunc := Func("Tag").Bind(mu10)
    SetTimer, %Tagfunc%, 300
    OnlyDrink := mu6 = "Food + Protein" ? "Protein Shake" : "", DrinkIcon := "Protein", TrainItem := mu2 = "Squats" ? "Squat" : "Push up"
    EatFails := 0, DrinkFails := 0, DrinkCheck := 0, DrinkNow := false, TellEating := false, EquipFails := 0, EquipCheck := 0, LookAt := 0, HungerLost := 0, Clicks := 0, NextClick := 0, TrainFrom := 0, TrainTold := ""
    SlowNext(true)
    Gosub, ExtraVest
    Gosub, TMSetup ; takes the vest out of the slots again too

    Loop,
    {
        If (!LookAt or A_TickCount - LookAt >= 500) { ; everything that is not clicking, twice a second
            If !WinExist("ahk_exe RobloxPlayerBeta.exe") {
                StopMacro("Roblox is closed.")
            }

            WinActivate, ahk_exe RobloxPlayerBeta.exe
            LookAt := A_TickCount
            If (SPFatigueHit(mu8))
                Gosub, TMFatigueStop
            hud := HUD_Read(), hunger := hud.hunger, HungerLost := hunger = "" ? HungerLost + 1 : 0
            If (hud.down) { ; on the ground he can not take anything in the hand
                Notify("You were knocked, waiting until you stand up")
                WaitUntilUp(), SlowNext(true), EquipFails := 0, EquipCheck := 0, LookAt := 0
                Continue
            }

            If (HungerLost = 5)
                Ping("Can not see your hunger bar, so the macro does not eat.")
            Gosub, WTProtein
            If (DrinkNow) {
                Gosub, WTDrink
                EquipCheck := 0
            }

            If (hunger != "") and (hunger <= EatAt) {
                Gosub, TMEat
                TellEating := false, EquipCheck := 0, LookAt := 0
                Message("Eating")
                Continue
            }

            If (SpeedText != "Slow") and (hud.stam != "") and (hud.stam <= 8) ; slow ones: see SlowNext
                Gosub, RestStamina

            If (!EquipCheck or A_TickCount - EquipCheck > 5000) { ; is it still in the hand?
                ItemSlot := INV_DrinkSlot(TrainItem)
                If (ItemSlot) and (INV_Equip(ItemSlot) = 1) {
                    EquipFails := 0, EquipCheck := A_TickCount
                } else {
                    If (++EquipFails >= 3) {
                        StopMacro(ItemSlot ? "Can not take " TrainItem " in the hand." : "No " TrainItem " found in your slots or inventory.", mu10)
                    }

                    Gosub, TMSetup
                    LookAt := 0
                    Continue
                }
            }

            Win := HUD_Client(HUD_Window())
            TrainFrom := TrainFrom ? TrainFrom : A_TickCount, TrainText := mu2 ", " (A_TickCount - TrainFrom) // 60000 " min"
            If (TrainText != TrainTold) ; one click is not one push up, so the clicks are not shown
                Notify(TrainText), TrainTold := TrainText
        }

        If (A_TickCount < NextClick) {
            Sleep, 10
            Continue
        }

        If (SpeedText = "Slow") {
            Next := SlowNext()
            If (Next = "rest") {
                Gosub, RestStamina
                SlowNext(true), LookAt := 0
                Continue
            }

            If (Next = "wait") {
                Sleep, 50
                Continue
            }
        }

        NextClick := A_TickCount + ClickEvery
        HUD_KeepMouse(Round(Win.w * 0.125), Round(Win.h * 0.8)) ; on the floor, not on a button
        If (HUD_Front())
            Click, Down
        Sleep, 10
        Click, Up
        Clicks++
        If (DevMode = 1)
            RepLog(Clicks)
    }
Return

; Waits until he does not lie on the ground anymore, 3 looks in a row, 3 minutes at most
WaitUntilUp() {
    up := 0, from := A_TickCount
    While (up < 3 and A_TickCount - from < 180000) {
        Sleep, 500
        up := HUD_Read().down ? 0 : up + 1
    }
}

; Slow push ups and squats. One takes about 6 seconds, costs about 23 % stamina and can not be stopped. Started with less than that
; the stamina is gone in the middle of it and the game knocks you (29 Dec 2026). So it waits until one is over (the stamina
; does not fall anymore), remembers what it cost and only starts another one with enough left. Gives go, wait or rest
SlowNext(again := false) {
    static last := "", at := 0, from := "", cost := 0

    If (again) {
        last := "", from := ""
        Return
    }

    stam := HUD_Read().stam, now := A_TickCount
    If (stam = "") ; can not see it: click every 0.9 s
        Return "go"

    If (last = "" or stam < last - 0.3) { ; it falls, so he is still moving
        from := last = "" ? "" : from = "" ? last : from
        last := stam, at := now
        Return "wait"
    }
    If (stam > last + 0.3)
        last := stam
    If (now - at < 500)
        Return "wait"

    If (from != "" and from - last >= 3)
        cost := Max(cost, from - last)
    from := ""
    Return stam < (cost ? Min(80, Max(30, cost * 1.25)) : 50) ? "rest" : "go" ; the first one: nobody knows the cost yet
}

; Only with DevMode: writes down for the first 60 s how he moves (a tiny grey picture of the middle)
; and the stamina, to find out how one push up or squat can be counted
RepLog(clicks) {
    static from := 0, last := 0, text := "", small := ""

    now := A_TickCount
    If (!from) {
        from := now, small := HUD_NewSurface(24, 24)
        FileDelete, %LogDir%\push-ups.txt
    }

    If (!small or now - from > 62000 or now - last < 60)
        Return

    last := now, c := HUD_Client(HUD_Window()), screen := DllCall("GetDC", "Ptr", 0, "Ptr")
    DllCall("SetStretchBltMode", "Ptr", small.dc, "Int", 4)
    DllCall("StretchBlt", "Ptr", small.dc, "Int", 0, "Int", 0, "Int", 24, "Int", 24, "Ptr", screen, "Int", c.x + Round(c.w / 2 - c.h * 0.22), "Int", c.y + Round(c.h * 0.38), "Int", Round(c.h * 0.44), "Int", Round(c.h * 0.44), "UInt", 0xCC0020)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", screen), DllCall("GdiFlush"), pic := ""
    Loop, 576
        p := NumGet(small.p + 0, (A_Index - 1) * 4, "UInt"), pic .= Chr(48 + ((p >> 16 & 255) + (p >> 8 & 255) + (p & 255)) // 13)
    text .= now " " clicks " " Round(HUD_Read().stam, 2) " " pic "`n"
    If (StrLen(text) > 20000) or (now - from > 60000) {
        FileAppend, %text%, %LogDir%\push-ups.txt
        text := ""
    }
}
