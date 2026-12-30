; ============================================================
; macro/trainings/striking-power/food.ahk
; Drinks scalar and eats from the slots.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; The scalar icon is gone: drink one from wherever it is. The camera does not move,
; except when the inventory has to be opened.
SPDrinkScalar:
    Notify("Scalar ran out, drinking")
    Sendinput, % sw("BackSpace")
    Sleep, 200
    ScalarSlot := INV_GetDrink("Scalar")
    SPReady()
    If (!HUD_Front()) ; closed: that does not mean that the scalar ran out
        Return

    If (ScalarSlot) {
        Sendinput, % sw(Mod(ScalarSlot, 10))
        Sleep, 400
        If (HUD_Front())
            Click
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
            SP4 := "Food"
        }
    } else {
        Without("Scalar Ran Out, Continue Macroing")
        SP4 := "Food", FoodSlot := 2
    }

    Gosub, SPEquip
    RhythmDue := true
Return

; Hungry during SP without the in-game macro: eat from the slots, refill them when empty.
SPSlotEat:
    Notify("Eating")
    Message("Eating")
    Ate := HUD_EatSlots(INV_FoodKeys(FoodSlot)), Setup := true
    hunger := HUD_Read().hunger
    FoodLeft := INV_FoodKeys(FoodSlot) != ""

    If (hunger != "") and (hunger < 90 or hunger <= EatAt) and (!FoodLeft) {
        Notify("Slots are empty, looking in the inventory")
        Setup := INV_FillSlots(SP4 = "Food + Scalar" ? "Scalar" : "")
        If (Setup) {
            FoodSlot := Setup.first
            Ate := HUD_EatSlots(INV_FoodKeys(FoodSlot)) or Ate
        }

        hunger := HUD_Read().hunger
    }

    If (Ate) {
        EatFails := 0
    } else If (hunger != "") and (hunger <= EatAt) {
        If (AutoWalk) {
            Gosub, % "AutoFood"
        } else If (!FoodLeft) {
            StopMacro(Setup ? "Food Ran Out" : "Could not read the inventory, so there is no food in the slots.", SP10)
        } else If (++EatFails >= 3) {
            StopMacro("There is food in the slots, but eating it does not work.", SP10)
        }
    }

    Gosub, SPEquip
Return

; ------------------------------------------------------------
; Punching
; ------------------------------------------------------------
