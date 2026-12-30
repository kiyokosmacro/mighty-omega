; ============================================================
; macro/inventory/food/eating.ahk
; Food: finding it, filling the slots and eating.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; In the slots
; ------------------------------------------------------------

; Keys of the slots with food, last slot first ("0,9,8"). "" = no food.
INV_FoodKeys(first := 2) {
    Loop, 3
    {
        v := INV_Look()
        if (v)
            break

        Sleep, 150
    }

    if (!v)
        return ""

    keys := "", i := 10

    while (i >= first) {
        if (v.slots[i].food)
            keys .= (keys = "" ? "" : ",") Mod(i, 10)
        i--
    }

    return keys
}

; Food in the bag, in reading order. Taken from the end, so the items before it do not
; move when it is gone and the positions stay right.
INV_FoodTiles(v) {
    foods := []
    if (v)
        for _, t in v.tiles
            if (t.food)
                foods.Push(t)
    return foods
}

; Waits until a slot shows food after a drag. The slot was empty, so what looks a bit like the food we dragged is that food.
; It is remembered, because without a number it is only food when the picture is nearly the same
INV_SlotGotFood(v, i, sig, from := "") {  ; from = where it was in the bag, to notice a miss sooner
    static lands := ""  ; how long the game needs until it shows in the slot, the slowest so far
    start := A_TickCount

    Loop
    {
        took := A_TickCount - start
        box := INV_ReadAt(v.g.x[i], v.g.y, v.g.size, true)
        if (!box.food and box.item and (box.drink = "" or box.drink = "not sure") and INV_Likeness(sig, box.sig) >= 0.62)
            INV_Remember(box.sig), box.food := true

        if (box.food) {
            lands := lands = "" ? took : Max(lands, took)
            return true
        }

        if (took > 700)
            return false
        if (from and lands != "" and took > 2 * lands + 200 and INV_ReadAt(from.x, from.y, from.size, false).food)
            return INV_ReadAt(v.g.x[i], v.g.y, v.g.size, true).food ? true : false

        Sleep, 40
    }
}

; Fills the empty slots from this one to 0 with food from the open bag. Returns how many have food.
INV_PutFood(ByRef v, first) {
    hwnd := HUD_Window(), count := 0

    Loop, 3  ; again when a drag got lost, or the last slot stays empty
    {
        foods := INV_FoodTiles(v), i := first, fails := 0, count := 0, missed := false

        while (v and i <= 10) {
            if (v.slots[i].food) {
                count++, i++
                continue
            }

            if (v.slots[i].item or !foods.Length()) {  ; still taken, or nothing left to put in
                i++
                continue
            }

            t := foods.Pop()

            if (INV_ReadAt(t.x, t.y, t.size, false).food) {  ; still there? never grab blindly
                INV_Drag(hwnd, t.x, t.y, v.g.x[i], v.g.y)
                if (INV_SlotGotFood(v, i, t.sig, t)) {
                    count++, i++
                    continue
                }

                missed := true

                ; still in the bag and the slot still empty: the game missed it, so the same food again, a bit slower
                if (INV_ReadAt(t.x, t.y, t.size, false).food and !INV_ReadAt(v.g.x[i], v.g.y, v.g.size, true).item) {
                    INV_Drag(hwnd, t.x, t.y, v.g.x[i], v.g.y, true)
                    if (INV_SlotGotFood(v, i, t.sig)) {
                        INV_DragPace(1), count++, i++
                        continue
                    }

                    if (INV_ReadAt(t.x, t.y, t.size, false).food and !INV_ReadAt(v.g.x[i], v.g.y, v.g.size, true).item)
                        continue  ; twice nothing: a fake copy, take the next food
                }
            }

            missed := true
            if (++fails >= 4)
                break

            v := INV_Look(true), foods := INV_FoodTiles(v)  ; not as expected, read everything again
        }

        if (!missed or !v or count >= 11 - first)
            break

        Sleep, 100
        v := INV_Look(true)
    }

    return count
}

; ------------------------------------------------------------
; Eating
; ------------------------------------------------------------

; Eats from the hotbar, using only the hunger bar. Returns true if hunger went up.
HUD_EatSlots(slots := "0,9,8,7,6,5,4,3,2", target := 95) {
    first := HUD_Read().hunger, best := first
    if (first = "")
        return false
    if (!HUD_ShiftLock(false))
        return false

    c := HUD_Client(HUD_Window())
    if (HUD_Front())
        Send, {Backspace}

    Loop, Parse, slots, `,
    {
        if (HUD_Front())
            SendInput, % sw(A_LoopField)
        Sleep, 300
        rose := A_TickCount

        Loop {
            HUD_Click(c.w * 0.125, c.h * 0.8)
            Sleep, 100
            h := HUD_Read().hunger
            if (h != "" and h >= target)
                return true
            if (!HUD_Front())
                return false
            if (h != "" and h > best + 0.5)
                best := h, rose := A_TickCount
        } Until (A_TickCount - rose > 2500)
    }

    return best - first >= 3
}
