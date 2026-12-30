; ============================================================
; macro/trainings/durability/training.ahk
; Solo Durability: buys it, trains and stops at the HP you picked.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Solo Durability: buy it, click to start (it takes HP), click again to stop, wait for HP.
Dura:
    If (!AllChosen("d2", "d8", "d10", "d12") or !OpenRoblox())
        Return

    Gui, Submit, Hide
    Gui, Destroy

    d4 := FatigueValue(d4)
    CheckVars([d2, d4 "", 20, d8, d10, d12], "Durability")

    global DuraOn := false
    Again := "Put your mouse on the Solo Durability pad, then press K.", StartMouse := "the pad"
    CoordMode, Mouse, Screen

    Loop,
    {
        KeyK(false) ; K does nothing while the box is open
        MsgBox, 262208, Kiyoko's Mighty Omega Macro, %Again%
        KeyK(true)
        Notify("Press on K to continue")
        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Gosub, WaitForK
        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Sleep, 300
        MouseGetPos, PadX, PadY
        Win := HUD_Client(HUD_Window()), PadX -= Win.x, PadY -= Win.y
        If (PadX >= 0 and PadY >= 0 and PadX < Win.w and PadY < Win.h)
            Break

        Again := "Your mouse was not in Roblox. Put it on the Solo Durability pad, then press K."
    }

    EatAt := EatAtNumber() ; hunger % to eat at

    Notify("Stopping at " d4 "% body fatigue, " d12 "% HP")
    If (!HUD_ShiftLock(false))
        Ping("Could not turn shift lock off. Turn it off yourself.")

    ; Solo Durability on slot 1, food on 2-0, the style and the rest in the inventory
    Look := INV_Look(), FoodCount := 0, InTheWay := Look.slots[1].item and Look.slots[1].drink != "Solo Durability"

    Loop, 9
    {
        If (Look.slots[A_Index + 1].food)
            FoodCount++
        else If (Look.slots[A_Index + 1].item)
            InTheWay := true
    }

    If (!Look or InTheWay or FoodCount < 9) { ; also when one slot is empty
        Notify("Setting up your slots")
        If (!INV_FillSlots("Solo Durability", true))
            Notify("Could not set up the slots")
    }

    global recordingtype := d10
    ClipNote()

    ; The training paints the name red too. So the name is only watched while resting, once the red
    ; of the training is gone. Before that, HP going down without training means an attack.
    Tagfunc := Func("Tag").Bind(d8)
    RedWait := true, RedCheck := 0, NotRed := 0
    BuyFails := 0, StartFails := 0, EatFails := 0, HudLost := 0, IdleHP := "", WaitFrom := 0, DuraRound := 0, DuraEnd := 0

    Loop,
    {
        If !WinExist("ahk_exe RobloxPlayerBeta.exe") {
            StopMacro("Roblox is closed.")
        }

        WinActivate, ahk_exe RobloxPlayerBeta.exe
        HUD_KeepMouse(PadX, PadY)
        hud := HUD_Read()

        If (hud.hp = "" or hud.hunger = "") {
            If (!HudLost)
                HudLost := A_TickCount
            If (A_TickCount - HudLost > 30000) {
                Ping("Can not see the HP and hunger bars for 30 seconds.")
                HudLost := A_TickCount + 270000
            }

            Sleep, 300
            Continue
        }

        HudLost := 0

        ; HP goes down shortly after a round: it is still on. Not later, then a click could start it.
        If (DuraEnd and A_TickCount - DuraEnd < 10000 and IdleHP != "" and hud.hp < IdleHP - 2) {
            Notify("HP still goes down, stopping again")

            If (!DuraStop()) { ; clicking does not help, so it is not the training
                SetTimer, %Tagfunc%, -1
                Sleep, 1000
                RedWait := true, NotRed := 0, DuraEnd := A_TickCount
            }

            IdleHP := ""
            Continue
        }

        If (RedWait and A_TickCount - RedCheck > 500) {
            RedCheck := A_TickCount, NotRed := HUD_InCombat() = 0 ? NotRed + 1 : 0
            If (NotRed >= 3) {
                RedWait := false
                SetTimer, %Tagfunc%, 300
            }
        }

        If (IdleHP != "" and hud.hp < IdleHP - 3) {
            Sleep, 200
            LowHP := HUD_Read().hp ; look twice

            If (LowHP != "" and LowHP < IdleHP - 3) {
                Notify("Losing HP without training")
                SetTimer, %Tagfunc%, -1 ; does nothing when the name is not red
                Sleep, 1000
                IdleHP := "", RedWait := true, NotRed := 0
                Continue
            }
        }

        IdleHP := IdleHP = "" ? hud.hp : Max(IdleHP, hud.hp)
        If (SPFatigueHit(d4)) {
            StopMacro(FatigueText(), d8)
        }

        If (hud.hunger <= EatAt) {
            Gosub, DuraEat
            IdleHP := ""
            Continue
        }

        If (hud.hp < 95) {
            If (!WaitFrom) {
                WaitFrom := A_TickCount
                Notify("Waiting for HP, now " Round(hud.hp) "%")
            } else If (A_TickCount - WaitFrom > 300000) {
                Ping("HP is not full after 5 minutes (" Round(hud.hp) " percent).")
                WaitFrom := A_TickCount
            }

            Sleep, 150
            Continue
        }

        WaitFrom := 0
        DuraSlot := INV_DrinkSlot("Solo Durability")

        If (!DuraSlot) {
            Gosub, DuraBuy
            IdleHP := ""

            If (!DuraSlot) {
                If (++BuyFails >= 3) {
                    StopMacro(HandEmpty ? "Can not buy Solo Durability. Check if you have enough money and if your mouse was on the pad." : HandEmpty = "" ? "Can not read your hotbar, move to a spot with another floor behind it." : "Can not buy Solo Durability, something stays in your hand.", d8)
                }

                Continue
            }
        }

        BuyFails := 0
        Equipped := INV_Equip(DuraSlot)

        If (Equipped != 1) {
            Notify("Could not equip it: " Equipped)
            If (++StartFails >= 4) {
                StopMacro("Can not equip Solo Durability.", d8)
            }

            Continue
        }

        DuraRound++
        Notify("Training, round " DuraRound)
        SetTimer, %Tagfunc%, Off
        RedWait := true, NotRed := 0
        Result := DuraTrain(d12, d4)
        Notify("Stopped: " Result)
        IdleHP := "", DuraEnd := A_TickCount

        If (Result = "did not start") {
            DuraRound--
            If (++StartFails >= 4) {
                StopMacro("Solo Durability does not start.", d8)
            }

            Continue
        }

        StartFails := 0

        If (Result = "could not stop") {
            Notify("HP goes down after stopping")
            SetTimer, %Tagfunc%, -1 ; 4 clicks did not help: most likely an attack
            Sleep, 1000
        }
    }
Return

; ------------------------------------------------------------
; Buying and food
; ------------------------------------------------------------
