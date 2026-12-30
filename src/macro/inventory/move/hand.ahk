; ============================================================
; macro/inventory/move/hand.ahk
; What is in the hand, putting it away and equipping a slot.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; What is in the hand
; ------------------------------------------------------------

; Is this slot equipped? The game makes its background gold.
; 1 = yes, 0 = no, -1 = the slot is empty, "" = the hotbar can not be read.
INV_Equipped(slot) {
    s := HUD_GrabUI()
    if (!s)
        return ""
    r := INV_SlotState(s, slot)
    HUD_Free(s)
    return r
}

INV_SlotState(s, slot) {
    g := INV_FindSlots(s, slot)
    if (!g)
        return ""
    if (!g.x[slot])
        return -1
    if (g.count = 10 and !INV_ReadBox(s, g.x[slot], g.y, g.size, true).item)
        return -1
    return INV_IsGold(s, g, slot) ? 1 : 0
}

INV_IsGold(s, g, slot) {
    gold := 0, grey := 0, y := Round(g.y + g.size * 0.36), x := Round(g.x[slot] - g.size * 0.4)
    while (x <= g.x[slot] + g.size * 0.4) {
        c := HUD_Px(s, x, y), x++
        if (INV_IsBg(c))
            ((c >> 16) - (c & 255) > 20) ? gold++ : grey++
    }
    return gold > grey
}

; Which slot is in the hand? 0 = none, "" = the hotbar can not be read.
INV_Held() {
    s := HUD_GrabUI()
    if (!s)
        return ""
    held := INV_FindHeld(s)
    HUD_Free(s)
    return held
}

INV_FindHeld(s) {
    g := INV_FindSlots(s)
    if (!g)
        return ""
    for slot, x in g.x
        if (INV_IsGold(s, g, slot))
            return slot
    return 0
}

; ------------------------------------------------------------
; Changing it
; ------------------------------------------------------------

; Puts away what is in the hand, with the key of its slot, and looks if it worked. Backspace
; does not always do it: the food stayed in the hand after eating. While eating the key may
; do nothing, so it tries for a while. Returns true when the hand is empty, "" when the hotbar
; can not be read.
INV_PutAway(ms := 8000) {
    begin := A_TickCount, empty := 0, blind := 0, checked := false

    Loop {
        held := INV_Held()

        if (held = "") {
            empty := 0, blind++

            ; the game hides the hotbar when every slot is empty, only the open inventory shows that
            if (blind >= 6 and !checked) {
                checked := true
                if (INV_NoItems())
                    return true
            }
        } else if (held = 0) {
            if (++empty >= 2)  ; twice, the hotbar can change for a moment
                return true
        } else {
            empty := 0
            Sendinput, % sw(Mod(held, 10))

            Loop, 10  ; go on as soon as it is gone, a second press too early would take it out again
            {
                Sleep, 60
                if (INV_Held() = 0) {
                    empty := 1
                    break
                }
            }
        }

        Sleep, % empty ? 60 : 150
    } Until (A_TickCount - begin > ms)
    return held = "" ? "" : false
}

; Equips a slot, only when it is not equipped yet: its key is a switch, so pressing it
; again takes the item off. Returns true, or the reason it did not work ("empty",
; "unreadable", "no change").
INV_Equip(slot) {
    pressed := false

    Loop, 3
    {
        ; look a few times, right after a menu or a key the hotbar still changes
        Loop, 3
        {
            now := INV_Equipped(slot)
            if (now = 1)
                return true
            if (!pressed and now = 0 and A_Index = 2)  ; not in the hand, no need to look longer
                break

            Sleep, % pressed ? 120 : 60
        }

        if (now = "")
            return "unreadable"
        if (now = -1)
            return "empty"
        if (A_Index = 3)  ; two presses changed nothing we can see, so it is back where it was
            return "no change"

        Sendinput, % sw(Mod(slot, 10))
        pressed := true

        Loop, 6  ; go on as soon as it is gold, but never press again too early: that takes it out of the hand
        {
            Sleep, 60
            if (INV_Equipped(slot) = 1)
                return true
        }
    }
}

; Before items are moved: nothing that moves may be in the hand. stay = 1: the style on slot 1 is not
; moved, so it can stay there.
INV_FreeHand(stay := 0) {
    held := INV_Held()
    if (held = "") {  ; can not be read
        Sendinput, % sw("BackSpace")
        Sleep, 200
    } else if (held > stay) {
        INV_PutAway(3000)
    }
}
