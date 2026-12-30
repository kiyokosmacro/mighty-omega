; ============================================================
; macro/inventory/food/drinks.ahk
; Drinks like scalar and protein.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Slot number that holds this drink, or 0.
INV_DrinkSlot(name) {
    v := INV_Look()
    if (v)
        for i, box in v.slots
            if (box.drink = name)
                return i
    return 0
}

; Is this drink anywhere in the slots or the bag?
INV_HasDrink(v, name) {
    for _, list in [v.slots, v.tiles]
        for _, box in list
            if (box.drink = name)
                return true
    return false
}

; Makes sure a drink is in the hotbar. Only opens the inventory when it is not.
; Returns its slot number, or 0 when there is none left.
INV_GetDrink(name, home := 2) {
    slot := INV_DrinkSlot(name)
    if (slot)
        return slot
    if (!HUD_ShiftLock(false))
        return 0
    if (!INV_Open())
        return 0
    v := INV_Look(true), ok := INV_PlaceDrink(v, home, name)
    INV_Toggle()
    return ok ? home : 0
}

; Moves a drink to a slot, from another slot or from the open inventory.
; Returns true when it is there. v is read again after every change.
; The game sometimes shows fake copies of an item in the bag, which do not go in a slot.
; They look the same, so when one does not go in, the next copy is tried.
INV_PlaceDrink(ByRef v, slot, name) {
    hwnd := HUD_Window(), tried := {}

    Loop, 12
    {
        if (!v)
            return false
        if (v.slots[slot].drink = name)
            return true

        src := ""
        for i, box in v.slots
            if (i != slot and box.drink = name)
                src := {x: v.g.x[i], y: v.g.y}
        if (!src)
            for _, box in v.tiles
                if (box.drink = name and !(tried[box.x "," box.y] > 1)) {  ; every copy gets two tries
                    src := {x: box.x, y: box.y}
                    break
                }
        if (!src)
            return false
        if (v.slots[slot].item) {  ; make room first, then read again because the bag changed
            spot := INV_FreeSpot(v)
            INV_Drag(hwnd, v.g.x[slot], v.g.y, spot.x, spot.y)
        } else {
            k := src.x "," src.y
            INV_Drag(hwnd, src.x, src.y, v.g.x[slot], v.g.y, tried[k] ? true : false)
            tried[k] := tried[k] ? tried[k] + 1 : 1
        }

        Sleep, 80
        v := INV_Look(true)
    }

    return (v and v.slots[slot].drink = name) ? true : false
}
