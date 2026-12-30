; ============================================================
; macro/inventory/setup/fill.ahk
; Sets up the slots before a training.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Sets up the hotbar in this order:
;   1. everything that is not food goes from the slots to the bag
;   2. the drink (if one is wanted) goes on slot 2
;   3. food goes in the empty slots after it
; Slot 1 (combat) is never touched. Drinks are never used as food.
; Without any food, the skills stay where they are.
; solo = for Solo Durability: it goes on slot 1 instead of a drink on slot 2, the style moves to
; the bag, and slot 1 stays empty when it is not bought yet. Food goes on 2-0.
; fill = false: do not take food from the bag.
; Returns {food: slots with food, drink: true/false, first: first food slot},
; or "" when the inventory could not be read.
INV_FillSlots(drink := "", solo := false, fill := true) {
    if (!HUD_ShiftLock(false))
        return ""

    INV_FreeHand(solo ? 0 : 1)
    if (!INV_Open())
        return ""

    v := INV_Look(true), hwnd := HUD_Window(), placed := false, count := 0
    if (!v) {
        INV_Toggle()
        return ""
    }

    anyFood := INV_FoodTiles(v).Length() > 0
    Loop, 9
        if (v.slots[A_Index + 1].food)
            anyFood := true
    hasDrink := drink != "" and INV_HasDrink(v, drink)

    home := solo ? 1 : 2
    if (anyFood or solo)
        INV_ClearSlots(v, home, anyFood ? 10 : home, hasDrink ? drink : "", home)
    if ((hasDrink or solo) and v and v.slots[home].food)  ; food has to make room too
        INV_Drag(hwnd, v.g.x[home], v.g.y, INV_FreeSpot(v).x, INV_FreeSpot(v).y), v := INV_Look(true)
    if (hasDrink and v)
        placed := INV_PlaceDrink(v, home, drink)
    first := (placed and !solo) ? 3 : 2
    if (fill)
        count := INV_PutFood(v, first)
    INV_Toggle()
    return {food: count, drink: placed, first: first}
}

; For the treadmill: everything that is not food goes to the bag, the style on slot 1 too, then food goes in
; all 10 slots. Returns {food: slots with food}, or "" when the inventory could not be read.
INV_OnlyFood(drink := "", item := "") {  ; item = Push up or Squat on slot 1, then the drink, then food
    if (!HUD_ShiftLock(false))
        return ""

    INV_FreeHand(0)
    if (!INV_Open())
        return ""

    v := INV_Look(true), count := 0, placed := false, got := false, first := item = "" ? 1 : 2, keep := item = "" ? drink : item
    if (v)
        INV_ClearSlots(v, 1, 10, keep, keep = "" ? 0 : 1)
    if (v and item != "" and INV_HasDrink(v, item))
        got := INV_PlaceDrink(v, 1, item)
    if (v and drink != "" and INV_HasDrink(v, drink))
        placed := INV_PlaceDrink(v, first, drink)
    if (v)  ; what did not move keeps its slot, the others get food
        count := INV_PutFood(v, placed ? first + 1 : first)
    INV_Toggle()
    return v ? {food: count, drink: placed, item: got} : ""
}

; For Strike Speed: the item on slot 2 (empty when it is not bought yet), a drink on slot 3 when
; there is one, food on the rest, everything else in the bag. Slot 1 is not touched.
; Returns {food, drink, first} or "".
INV_SetupItem(item, drink := "") {
    if (!HUD_ShiftLock(false))
        return ""

    INV_FreeHand(1)
    if (!INV_Open())
        return ""

    v := INV_Look(true), placed := false, count := 0, first := 3
    if (v)
        INV_ClearSlots(v, 2, 10, item, 2)
    if (v and v.slots[2].food)
        INV_Drag(HUD_Window(), v.g.x[2], v.g.y, INV_FreeSpot(v).x, INV_FreeSpot(v).y), v := INV_Look(true)
    if (v and INV_HasDrink(v, item))
        INV_PlaceDrink(v, 2, item)
    if (v and drink != "" and INV_HasDrink(v, drink))
        placed := INV_PlaceDrink(v, 3, drink)
    if (v)
        first := placed ? 4 : 3, count := INV_PutFood(v, first)
    INV_Toggle()
    return v ? {food: count, drink: placed, first: first} : ""
}
