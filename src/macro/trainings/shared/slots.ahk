; ============================================================
; macro/trainings/shared/slots.ahk
; Sets up the slots and puts the light vest on.
; Treadmill, weight, push ups and running use this together. Change something here = test all four.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; The light vest for push ups, squats and running, once before the training starts
ExtraVest:
    If (VestJob != "")
        Gosub, TMVest
    VestJob := ""
Return

; One click puts it on, one more takes it off
TMVest:
    Begin := A_TickCount
    While (!INV_Look() and A_TickCount - Begin < 3000) ; the hotbar comes back a moment after leaving the treadmill
        Sleep, 200
    Notify("Putting the light vest on")
    VestResult := INV_UseOnce("Light Vest", VestRestore = true)
    TM_Log("light vest: " VestResult)
    Switch VestResult {
        case "on"     : Notify("Light vest is on")
        case "unsure" : Notify("Can not see your light vest, check it")
        case "none"   : Without("No light vest found, continuing without it.")
        default    : Without("Could not use the light vest, continuing without it.")
    }
Return

; Only food in the slots (and OnlyDrink on slot 1), everything else goes to the inventory. Also for the weights
TMSetup:
    Begin := A_TickCount

    Loop {
        Look := INV_Look(), FoodReady := false, InTheWay := false, DrinkReady := OnlyDrink = "", ItemReady := TrainItem = ""

        Loop, 10
        {
            If (Look.slots[A_Index].food)
                FoodReady := true
            else If (OnlyDrink != "" and Look.slots[A_Index].drink = OnlyDrink)
                DrinkReady := true
            else If (TrainItem != "" and Look.slots[A_Index].drink = TrainItem)
                ItemReady := true
            else If (Look.slots[A_Index].item)
                InTheWay := true
        }

        If (Look)
            Break

        Sleep, 200 ; the hotbar comes back a moment after leaving the treadmill
    } Until (A_TickCount - Begin > 3000)
    If (!Look or InTheWay or !FoodReady or !DrinkReady or !ItemReady) {
        Notify("Setting up your slots")
        Setup := INV_OnlyFood(OnlyDrink, TrainItem)
        If (!Setup) {
            Notify("Could not set up the slots")
        } else If (OnlyDrink != "" and !Setup.drink) {
            Without("No " OnlyDrink " found, continuing without it.")
            OnlyDrink := ""
        }
    }
Return

; ------------------------------------------------------------
; Food and drinks
; ------------------------------------------------------------
