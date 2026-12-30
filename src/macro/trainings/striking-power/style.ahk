; ============================================================
; macro/trainings/striking-power/style.ahk
; Is the style on slot 1, and putting it on.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Is slot 1 empty, or is there food, a drink or Solo Durability on it? Any other name counts as
; a style. The game hides the hotbar when all slots are empty, INV_NoItems finds that out. When it
; can not be read at all it says no, SPEquip tells the user later.
; The names of some styles look like a food or a drink (Street like Squat). So asked = the box was there once already and he
; pressed K again: then only an orange number still counts, that is food for sure. Nobody may be locked out by his style
NoStyle(v, asked := false) {
    If !IsObject(v)
        Return asked ? false : INV_NoItems()

    box := v.slots[1]
    If (box.label)
        Return true
    If (asked)
        Return false
    Return (!box.item or box.food or (box.drink != "" and box.drink != "not sure"))
}

; Puts the style (slot 1) on when it is not on. Pressing 1 while it is on takes it off,
; so the slot is looked at first: gold = equipped.
SPEquip:
    If (StyleFails >= 3 and A_TickCount - StyleTried < 60000) ; the user was told, tries again once a minute
        Return
    StyleTried := A_TickCount
    Equipped := INV_Equip(1)
    If (Equipped = 1) {
        StyleFails := 0
    } else {
        Notify("Style: " Equipped)
        If (++StyleFails = 3)
            Ping(Equipped = "empty" ? "Slot 1 is empty. Put your combat style on slot 1." : "Could not see if your style is equipped (" Equipped "). Equip it yourself.")
    }
Return

; ------------------------------------------------------------
; Food and scalar
; ------------------------------------------------------------
