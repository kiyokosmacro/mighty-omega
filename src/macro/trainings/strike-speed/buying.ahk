; ============================================================
; macro/trainings/strike-speed/buying.ahk
; Sets up the slots, buys Strike Speed, eats and drinks.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Slots and buying
; ------------------------------------------------------------

SSSetup:
    JustUsed := false
    Setup := INV_SetupItem("Strike Speed", SS2 = "Food + Scalar" ? "Scalar" : "")

    If (Setup) {
        FoodSlot := Setup.first
        If (SS2 = "Food + Scalar") and (!Setup.drink) {
            Without("No scalar found, continuing without it.")
            SS2 := "Food"
        }
    } else {
        Notify("Could not set up the slots")
    }
Return

; One click, then it waits for the item, because every click costs money.
SSBuy:
    Notify("Buying Strike Speed")
    HandEmpty := (JustUsed and SSHandEmpty()) ? true : INV_PutAway()
    JustUsed := false
    If (!HandEmpty) { ; with food in the hand the click would eat it
        Notify(HandEmpty = "" ? "Can not read your hotbar here" : "Something is still in your hand")
        Return
    }

    SSLog("click on the pad")
    HUD_Click(PadX, PadY, true)
    BuyTimer := A_TickCount

    Loop,
    {
        Sleep, 80
        ItemSlot := INV_DrinkSlot("Strike Speed")
    } Until (ItemSlot) or (A_TickCount - BuyTimer > 3500)
    SSLog("item in slot " ItemSlot)
    If (!ItemSlot) ; all slots full: then it is in the inventory
        ItemSlot := INV_GetDrink("Strike Speed", 2)
Return

; ------------------------------------------------------------
; Food and drinks
; ------------------------------------------------------------

SSEat:
    Notify("Eating")
    Message("Eating")
    Ate := HUD_EatSlots(INV_FoodKeys(FoodSlot)), Setup := true
    hunger := HUD_Read().hunger, FoodLeft := INV_FoodKeys(FoodSlot) != ""

    If (hunger != "") and (hunger < 90 or hunger <= EatAt) and (!FoodLeft) {
        Notify("Slots are empty, looking in the inventory")
        Gosub, SSSetup
        If (Setup)
            Ate := HUD_EatSlots(INV_FoodKeys(FoodSlot)) or Ate
        hunger := HUD_Read().hunger
    }

    If (Ate) {
        EatFails := 0
    } else If (hunger != "") and (hunger <= EatAt) {
        If (!FoodLeft) {
            StopMacro(Setup ? "Food Ran Out" : "Could not read the inventory, so there is no food in the slots.", SS8)
        } else If (++EatFails >= 3) {
            StopMacro("There is food in the slots, but eating it does not work.", SS8)
        }
    }

    INV_PutAway()
Return

SSDrink:
    Notify("Scalar ran out, drinking")
    INV_PutAway()
    ScalarSlot := INV_DrinkSlot("Scalar")
    If (!ScalarSlot) {
        Gosub, SSSetup ; also stops using scalar when there is none left
        ScalarSlot := SS2 = "Food + Scalar" ? INV_DrinkSlot("Scalar") : 0
    }

    If (ScalarSlot) and (INV_Equip(ScalarSlot) = 1) {
        Win := HUD_Client(HUD_Window())
        HUD_Click(Win.w * 0.125, Win.h * 0.8)
        DrinkTimer := A_TickCount, Drank := false

        Loop,
        {
            Sleep, 300
            Drank := HUD_HasStatus("Scalar")
        } Until (Drank = 1) or (A_TickCount - DrinkTimer > 12000) or !HUD_Front()
        If (!HUD_Front())
            Return
        If (Drank = 1) {
            Notify("Drank scalar")
            ScalarFails := 0
        } else If (++ScalarFails >= 2) { ; do not waste the whole stack
            Without("Drank scalar but can not see its icon. Continuing without scalar.")
            SS2 := "Food"
        }
    } else If (SS2 = "Food + Scalar") and (++ScalarFails >= 2) {
        Without("Could not drink the scalar. Continuing without it.")
        SS2 := "Food"
    }

    INV_PutAway()
Return

; ------------------------------------------------------------
; One round
; ------------------------------------------------------------
