; ============================================================
; macro/trainings/strike-speed/training.ahk
; Strike Speed: buys it, uses it and punches the glove.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Strike Speed: buy it, use it with one click, then punch the glove with the style every time it shows on the bag.
; Style on slot 1, Strike Speed on 2, scalar on 3 if wanted, food on the rest. No walking.
SS:
    If (!AllChosen("SS2", "SS8", "SS10") or !OpenRoblox())
        Return

    Gui, Submit, Hide
    Gui, Destroy

    SS4 := FatigueValue(SS4)
    CheckVars([SS2, SS4 "", 20, SS8, SS10], "StrikeSpeed")

    KeyK(false) ; K does nothing while a box is open
    PutWeights := AskGear("Do you want to put your limb weights on?", "No weights") = "on"
    Again := "Stand where you can reach the pad and the bag.`nPut your style on slot 1 and your mouse on the Strike Speed pad, then press K.", StartMouse := "the pad"
    CoordMode, Mouse, Screen

    StyleAsked := false

    Loop,
    {
        KeyK(false)
        MsgBox, 262208, Kiyoko's Mighty Omega Macro, %Again%
        KeyK(true)
        Notify("Press on K to continue")
        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Gosub, WaitForK
        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Sleep, 300
        MouseGetPos, PadX, PadY
        Win := HUD_Client(HUD_Window()), PadX -= Win.x, PadY -= Win.y
        If (PadX < 0 or PadY < 0 or PadX >= Win.w or PadY >= Win.h) {
            Again := "Your mouse was not in Roblox. Put it on the Strike Speed pad, then press K."
            Continue
        }

        StyleLook := INV_Look()
        If (!NoStyle(StyleLook, StyleAsked))
            Break

        StyleAsked := true, Again := (StyleLook.slots[1].label ? "There is food on slot 1. Put your style there." : "Can not see your style on slot 1. Is it there? Then just press K again.") "`n`nYour mouse has to be on the Strike Speed pad."
    }

    EatAt := EatAtNumber() ; hunger % to eat at

    Notify("Stopping at " SS4 "% body fatigue")
    If (!HUD_ShiftLock(false))
        Ping("Could not turn shift lock off. Turn it off yourself.")
    If (PutWeights)
        LimbWeights()
    FoodSlot := SS2 = "Food + Scalar" ? 4 : 3
    If (!INV_ItemReady(INV_Look(), "Strike Speed", SS2 = "Food + Scalar" ? "Scalar" : "")) {
        Notify("Setting up your slots")
        Gosub, SSSetup
    }

    global recordingtype := SS10
    ClipNote()
    Tagfunc := Func("Tag").Bind(SS8)
    SetTimer, %Tagfunc%, 300
    BuyFails := 0, StartFails := 0, EatFails := 0, HudLost := 0, SSRound := 0, JustUsed := false, ScalarFails := 0, ScalarCheck := 0

    Loop,
    {
        If !WinExist("ahk_exe RobloxPlayerBeta.exe") {
            StopMacro("Roblox is closed.")
        }

        WinActivate, ahk_exe RobloxPlayerBeta.exe
        hud := HUD_Read()

        If (hud.hunger = "") {
            If (!HudLost)
                HudLost := A_TickCount
            If (A_TickCount - HudLost > 30000) {
                Ping("Can not see the hunger bar for 30 seconds.")
                HudLost := A_TickCount + 270000
            }

            Sleep, 300
            Continue
        }

        HudLost := 0
        If (SPFatigueHit(SS4))
            Gosub, SSFatigueStop

        If (SS2 = "Food + Scalar") and (A_TickCount - ScalarCheck > 5000) {
            ScalarCheck := A_TickCount

            If (HUD_HasStatus("Scalar") = 0) {
                Sleep, 700 ; look twice, the icon may blink
                If (HUD_HasStatus("Scalar") = 0) {
                    Gosub, SSDrink
                    Continue
                }
            }
        }

        If (hud.hunger <= EatAt) {
            Gosub, SSEat
            Continue
        }

        ItemSlot := JustUsed ? 0 : INV_DrinkSlot("Strike Speed") ; just seen twice that it is gone

        If (!ItemSlot) {
            Gosub, SSBuy

            If (!ItemSlot) {
                If (++BuyFails >= 3) {
                    StopMacro(HandEmpty ? "Can not buy Strike Speed. Check if you have enough money and if your mouse was on the pad." : HandEmpty = "" ? "Can not read your hotbar, move to a spot with another floor behind it." : "Can not buy Strike Speed, something stays in your hand.", SS8)
                }

                Continue
            }
        }

        BuyFails := 0
        Equipped := INV_Equip(ItemSlot)

        If (Equipped != 1) {
            Notify("Could not equip it: " Equipped)
            If (++StartFails >= 4) {
                StopMacro("Can not equip Strike Speed.", SS8)
            }

            Continue
        }

        Notify("Training, round " (SSRound + 1))
        Result := SSTrain(ItemSlot, SS4)
        SSLog("round ended: " Result.why ", punches " Result.punches ", unseen " Result.blind ", M2 " Result.heavy)
        JustUsed := Result.why = "used up"
        If (JustUsed)
            SSDropStyle() ; the key needs a moment, the checks before buying run meanwhile
        Notify("Round ended: " Result.why ", punches " Result.punches)
        If (Result.punches)
            Notify("M2: " Result.heavy ", glove not seen: " Result.blind ", longest wait " Round(Result.gap / 1000, 1) " s")
        If (Result.why = "body fatigue")
            Gosub, SSFatigueStop
        If (Result.why = "could not equip the style") {
            StopMacro("Could not equip your style. Put it on slot 1.", SS8)
        }

        If (Result.punches >= 6) { ; a real round has about 20, a few can be a wrong count
            StartFails := 0, SSRound++
        } else If (++StartFails >= 2) {
            StopMacro("The glove does not show or can not be punched. Stand closer to the bag so you can see it.", SS8)
        }
    }
Return

SSFatigueStop:
    StopMacro(FatigueText(), SS8)
Return

; ------------------------------------------------------------
; Slots, buying and food
; ------------------------------------------------------------
