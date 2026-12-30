; ============================================================
; macro/trainings/durability/buying.ahk
; Buys Solo Durability and eats.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Clicks the pad once and waits for the item. Never clicks twice in a row, every click costs money.
DuraBuy:
    Notify("Buying Solo Durability")
    HandEmpty := INV_PutAway()
    If (!HandEmpty) { ; with food in the hand the click would eat it
        Notify(HandEmpty = "" ? "Can not read your hotbar here" : "Something is still in your hand")
        Return
    }

    HUD_Click(PadX, PadY)

    Loop, 12
    {
        Sleep, 250
        DuraSlot := INV_DrinkSlot("Solo Durability")
    } Until (DuraSlot)
    If (!DuraSlot) ; all slots full: then it is in the inventory
        DuraSlot := INV_GetDrink("Solo Durability", 1)
Return

DuraEat:
    Notify("Eating")
    Message("Eating")
    Ate := HUD_EatSlots(INV_FoodKeys(2)), Setup := true
    hunger := HUD_Read().hunger, FoodLeft := INV_FoodKeys(2) != ""

    If (hunger != "") and (hunger < 90 or hunger <= EatAt) and (!FoodLeft) {
        Notify("Slots are empty, looking in the inventory")
        Setup := INV_FillSlots("Solo Durability", true)
        If (Setup)
            Ate := HUD_EatSlots(INV_FoodKeys(2)) or Ate
        hunger := HUD_Read().hunger
    }

    If (Ate) {
        EatFails := 0
    } else If (hunger != "") and (hunger <= EatAt) {
        If (!FoodLeft) {
            StopMacro(Setup ? "Food Ran Out" : "Could not read the inventory, so there is no food in the slots.", d8)
        } else If (++EatFails >= 3) {
            StopMacro("There is food in the slots, but eating it does not work.", d8)
        }
    }

    INV_PutAway()
Return

; ------------------------------------------------------------
; One round
; ------------------------------------------------------------
