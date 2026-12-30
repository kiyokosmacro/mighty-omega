; ============================================================
; macro/inventory/setup/style.ahk
; Puts the style back on slot 1.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Puts the style back on slot 1. sig = how its name looked there at the start. "ok" = it is there already,
; "moved", or "no" = not found or it did not work
INV_StyleBack(sig) {
    v := INV_Look()
    if (INV_StyleThere(v, sig))
        return "ok"
    if (sig = "" or !HUD_ShiftLock(false))
        return "no"

    INV_FreeHand(1)
    if (!INV_Open())
        return "no"

    v := INV_Look(true), done := "no"

    Loop, 4
    {
        if (!v)
            break
        if (INV_StyleThere(v, sig)) {
            done := "moved"
            break
        }

        best := 0.62, src := ""
        for k, box in v.slots
            if (k > 1 and box.item and !box.label and INV_Likeness(sig, box.sig) >= best)
                best := INV_Likeness(sig, box.sig), src := {x: v.g.x[k], y: v.g.y}
        for _, box in v.tiles
            if (box.item and !box.label and INV_Likeness(sig, box.sig) >= best)
                best := INV_Likeness(sig, box.sig), src := {x: box.x, y: box.y}

        if (!src) {  ; not found anywhere else, so what is on slot 1 is most likely the style
            if (v.slots[1].item and !v.slots[1].food and v.slots[1].drink = "")
                done := "ok"
            break
        }

        if (v.slots[1].item)  ; something else is in the way
            INV_Drag(HUD_Window(), v.g.x[1], v.g.y, INV_FreeSpot(v).x, INV_FreeSpot(v).y)
        else
            INV_Drag(HUD_Window(), src.x, src.y, v.g.x[1], v.g.y, A_Index > 1)
        Sleep, 150
        v := INV_Look(true)
    }

    INV_Toggle()
    return done
}

; Is the style on slot 1? Compared with its picture when there is one, a skill can be there too. The picture says more than
; food or drink: the names of some styles look like one
INV_StyleThere(v, sig) {
    if (!v or !v.slots[1].item or v.slots[1].label)
        return false
    if (IsObject(sig))
        return INV_Likeness(sig, v.slots[1].sig) >= 0.62
    return !v.slots[1].food and v.slots[1].drink = ""
}
