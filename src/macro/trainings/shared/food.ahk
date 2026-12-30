; ============================================================
; macro/trainings/shared/food.ahk
; Eats and drinks.
; Treadmill, weight, push ups and running use this together. Change something here = test all four.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

TMEat:
    Notify("Eating")
    TellEating := true, EatFrom := A_TickCount ; the message is sent once he is on the treadmill again, it can take seconds
    Ate := HUD_EatSlots(INV_FoodKeys(1)), Setup := true
    hunger := HUD_Read().hunger, FoodLeft := INV_FoodKeys(1) != ""

    If (hunger != "") and (hunger < 90 or hunger <= EatAt) and (!FoodLeft) {
        Notify("Slots are empty, looking in the inventory")
        Setup := INV_OnlyFood(OnlyDrink, TrainItem)
        If (Setup)
            Ate := HUD_EatSlots(INV_FoodKeys(1)) or Ate
        hunger := HUD_Read().hunger
    }

    If (Ate) {
        EatFails := 0
    } else If (hunger != "") and (hunger <= EatAt) {
        If (!FoodLeft) {
            StopMacro(Setup ? "Food Ran Out" : "Could not read the inventory, so there is no food in the slots.", T12)
        } else If (++EatFails >= 3) {
            StopMacro("There is food in the slots, but eating it does not work.", T12)
        }
    }

    TM_Log("eating took " A_TickCount - EatFrom " ms, hunger " Round(hunger))
    INV_PutAway()
    TM_Log("hand empty")
    If (Ate) {
        WH_Status("", true) ; the new picture takes the place of the old one, no new message
    }
Return

; Is the icon of the drink (DrinkIcon) gone? Looks every 5 seconds, and twice before it counts
WTProtein:
    If (OnlyDrink = "" or DrinkNow or A_TickCount - DrinkCheck < 5000)
        Return
    DrinkCheck := A_TickCount
    If (HUD_HasStatus(DrinkIcon) = 0) {
        Sleep, 300
        DrinkNow := HUD_HasStatus(DrinkIcon) = 0
    }
Return

WTDrink:
    DrinkNow := false
    If (OnlyDrink = "")
        Return

    Notify("Drinking " OnlyDrink)
    INV_PutAway()
    DrinkSlot := INV_DrinkSlot(OnlyDrink)
    If (!DrinkSlot) {
        Gosub, TMSetup ; also stops using it when there is none left
        DrinkSlot := OnlyDrink != "" ? INV_DrinkSlot(OnlyDrink) : 0
    }

    If (DrinkSlot) and (INV_Equip(DrinkSlot) = 1) {
        Win := HUD_Client(HUD_Window())
        HUD_Click(Win.w * 0.125, Win.h * 0.8)
        DrinkTimer := A_TickCount, Drank := false

        Loop,
        {
            Sleep, 300
            Drank := HUD_HasStatus(DrinkIcon)
        } Until (Drank = 1) or (A_TickCount - DrinkTimer > 12000)
        If (Drank = 1) {
            Notify("Drank " OnlyDrink)
            DrinkFails := 0
        } else If (++DrinkFails >= 2) { ; do not waste the whole stack
            Without("Drank " OnlyDrink " but can not see its icon. Continuing without it.")
            OnlyDrink := ""
        }
    } else If (OnlyDrink != "") and (++DrinkFails >= 2) {
        Without("Could not drink " OnlyDrink ". Continuing without it.")
        OnlyDrink := ""
    }

    INV_PutAway()
Return

; ------------------------------------------------------------
; Stamina and stop
; ------------------------------------------------------------
