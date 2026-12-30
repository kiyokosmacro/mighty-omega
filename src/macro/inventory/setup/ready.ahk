; ============================================================
; macro/inventory/setup/ready.ahk
; Are the slots fine already? Then the bag stays closed.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Looks at the closed hotbar: is it fine as it is? True when there is food in it, nothing
; else in slots 2-0, and the drink too if one is wanted. Then the bag can stay closed.
; Returns {food, drink, first} like INV_FillSlots, or "" when it has to be set up.
INV_SlotsReady(drink := "") {
    return INV_CheckReady(INV_Look(), drink)
}

INV_CheckReady(v, drink) {
    if (!v)
        return ""

    count := 0, has := 0

    Loop, 9
    {
        box := v.slots[A_Index + 1]
        if (box.food)
            count++
        else if (drink != "" and box.drink = drink)
            has := A_Index + 1
        else if (box.item)
            return ""
    }

    if (count < (drink != "" ? 8 : 9) or (drink != "" and !has))  ; an empty slot: look in the bag for more food
        return ""

    return {food: count, drink: has > 0, first: 2}
}

; Are the closed slots already like INV_SetupItem makes them?
INV_ItemReady(v, item, drink := "") {
    if (!IsObject(v) or (v.slots[2].item and v.slots[2].drink != item))
        return false
    if (drink != "" and v.slots[3].drink != drink)
        return false

    food := 0

    Loop, 8
    {
        b := v.slots[A_Index + 2]
        if (b.food)
            food++
        else if (b.item and !(A_Index = 1 and drink != "" and b.drink = drink))
            return false
    }

    return food >= (drink != "" ? 7 : 8)  ; an empty slot: look in the bag for more food
}
