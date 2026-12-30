; ============================================================
; macro/inventory/gear/wear.ahk
; Puts the light vest or the limb weights on.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Uses an item once and puts it back in the bag: for the Limb Weights at the start of SP.
; In a slot already: just uses it there. Else it goes in an empty slot, or in the last slot,
; and what was in that slot is put back after.
; Returns "on", "unsure" (clicked, but the bands were not seen), "none" (not in the slots
; or the bag) or "failed".
INV_UseOnce(name, restore := true) {  ; the user said it is not on, so it does not look first
    if (!HUD_ShiftLock(false))
        return "failed"

    slot := INV_DrinkSlot(name)
    if (slot)
        return (name = "Light Vest" ? INV_ClickSlot(slot, name) : INV_WearSlot(slot))
    if (!INV_Open())
        return "failed"

    v := INV_Look(true)
    if (!v or !INV_HasDrink(v, name)) {
        INV_Toggle()
        return v ? "none" : "failed"
    }

    slot := 10

    Loop, 9
        if (!v.slots[11 - A_Index].item) {
            slot := 11 - A_Index
            break
        }
    old := v.slots[slot], result := "failed", ok := false, hwnd := HUD_Window()
    if (!old.item)  ; the fast way: one drag, then look at that slot only
        for _, t in v.tiles
            if (t.drink = name) {
                INV_Drag(hwnd, t.x, t.y, v.g.x[slot], v.g.y)
                Sleep, 80
                ok := INV_ReadAt(v.g.x[slot], v.g.y, v.g.size, true).drink = name
                if (!ok)
                    v := INV_Look(true)
                break
            }
    if (!ok)
        ok := INV_PlaceDrink(v, slot, name)
    INV_Toggle(150)
    if (ok)
        result := (name = "Light Vest" ? INV_ClickSlot(slot, name) : INV_WearSlot(slot))
    if (!restore)  ; the slots are set up next, that puts everything in its place
        return result

    ; back to how it was
    if (!INV_Open())
        return result

    Loop, 3
    {
        v := INV_Look(true)
        if (!v)
            break

        if (v.slots[slot].drink = name) {
            spot := INV_FreeSpot(v)
            INV_Drag(hwnd, v.g.x[slot], v.g.y, spot.x, spot.y)

            if (!old.item) {
                Sleep, 80
                if (!INV_ReadAt(v.g.x[slot], v.g.y, v.g.size, true).item)  ; done, no need to read everything again
                    break
            }
        } else if (old.item and !v.slots[slot].item) {
            src := ""
            for _, t in v.tiles
                if (t.food = old.food and t.drink = old.drink and INV_SameItem(t.sig, old.sig))
                    src := t
            if (!src)
                break

            INV_Drag(hwnd, src.x, src.y, v.g.x[slot], v.g.y)
        } else {
            break
        }

        Sleep, 100
    }

    INV_Toggle()
    return result
}

; Uses the item one time and puts it out of the hand. For the light vest: a second click would take
; it off again. Returns "on", "unsure" (clicked, but the green was not seen) or "failed".
INV_ClickSlot(slot, name) {
    green := INV_Green(), again := false
    if (INV_Equip(slot) != 1)
        return "failed"

    Sleep, 100
    c := HUD_Client(HUD_Window()), held := INV_Green()
    HUD_Click(c.w * 0.125, c.h * 0.8, true)
    clicked := A_TickCount

    Loop {  ; go on as soon as the vest shows
        now := INV_Green()
        if (held != "" and now != "" and now >= held * 1.5 + 60) {
            INV_PutAway(3000)
            return "on"
        }

        Sleep, 40
    } Until (A_TickCount - clicked > 600)
    ; click again only when green went away: then it was on already and the click took it off. Until it is back
    if (held != "" and held >= 60)
        Loop, 3
        {
            if (!INV_WaitGreen(held, true, 1000))
                break

            again := true
            HUD_Click(c.w * 0.125, c.h * 0.8)
            Sleep, 300
            back := INV_WaitGreen(held, false, 1500)
            TM_Log("light vest: it came off, clicked again, " (back ? "back on" : "still off"))
            if (back)
                break
        }
    INV_PutAway(3000)
    if (INV_IsOn(name))
        return "on"
    if (again)
        return INV_GreenGone(green) ? "unsure" : "on"
    if (!INV_GreenGone(green) or INV_Equip(slot) != 1)
        return "unsure"

    Sleep, 200
    HUD_Click(c.w * 0.125, c.h * 0.8)
    Sleep, 600
    INV_PutAway(3000)
    return INV_IsOn(name) or !INV_GreenGone(green) ? "on" : "unsure"
}

; Holds the Limb Weights and clicks to put them on. A click switches them on or off, and
; the gold slot only means they are held. When they are on, the character has grey-blue
; bands on the ankles. Clothes can have that color too, so only the CHANGE after a click
; counts: more = on, less = the click took them off, so click again.
INV_WearSlot(slot) {
    if (INV_Equip(slot) != 1)
        return "failed"

    Sleep, 100
    c := HUD_Client(HUD_Window()), least := 50 * (c.h / 1080) ** 2  ; the bands are about 380 at 1080 high
    was := INV_LegsNow()  ; sees them in the dark too, where the color does not work. Slow (0.3 s), so only once
    before := 0
    Loop, 4
        before := Max(before, INV_BandsNow())

    Loop, 2
    {
        HUD_Click(c.w * 0.125, c.h * 0.8, true)
        clicked := A_TickCount, result := "unsure", after := 0, legsSeen := false, looks := 0

        Loop {  ; go on as soon as they show
            now := INV_BandsNow()
            if (now - before >= least) {
                result := "on"
                break
            }

            if (A_TickCount - clicked > 600) {  ; the picture from before the click is gone by now
                after := Max(after, now)
                if (++looks = 1 or Mod(looks, 8) = 0)
                    legsSeen := INV_LegsNow() or legsSeen
                if (legsSeen and !was) {
                    result := "on"
                    break
                }
            }

            Sleep, 30
        } Until (A_TickCount - clicked > 1700)
        if (result = "on")
            break
        if (before - after < least and (legsSeen or !was)) {  ; no change: a lost click, or the legs can not be seen
            result := legsSeen ? "on" : "unsure"
            break
        }

        before := after, was := false  ; they were on already and came off: once more
    }

    if (INV_Equipped(slot) = 1) {
        Sendinput, % sw(Mod(slot, 10))
        Sleep, 150
    }

    return result
}
