; ============================================================
; macro/inventory/read/items.ahk
; Reads what is in the slots and in the bag.
; Food and drinks have an orange "x12" label, the last piece has none. Skills and tools only have a white name.
; Always turn shift lock off first (HUD_ShiftLock(false)).
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Everything
; ------------------------------------------------------------

; Reads everything: {g, slots: [10], tiles: [...]} or "" when there is no hotbar.
INV_Look(withTiles := false) {
    s := HUD_GrabUI()
    if (!s)
        return ""
    v := INV_Parse(s, withTiles)
    HUD_Free(s)
    return v
}

INV_Parse(s, withTiles) {
    g := INV_FindSlots(s)
    if (!g)
        return ""

    v := {g: g, slots: [], tiles: []}
    Loop, 10
        v.slots.Push(g.x[A_Index] ? INV_ReadBox(s, g.x[A_Index], g.y, g.size, true) : {item: false, label: false, sig: ""})
    if (withTiles and g.count = 10)
        v.tiles := INV_FindTiles(s, g)

    for _, list in [v.slots, v.tiles]
        for _, box in list {
            box.drink := box.item ? INV_ItemName(box) : ""
            if (box.label and box.drink = "")
                INV_Remember(box.sig)
        }
    for _, list in [v.slots, v.tiles]
        for _, box in list
            box.food := box.drink = "" and (box.label or (box.item and INV_IsKnown(box.sig)))
    return v
}

; ------------------------------------------------------------
; One item
; ------------------------------------------------------------

; Quick read of one slot or bag tile, without reading everything again.
INV_ReadAt(x, y, size, isSlot) {
    s := HUD_GrabUI()
    if (!s)
        return {item: false, label: false, food: false, drink: "", sig: ""}
    box := INV_ReadBox(s, x, y, size, isSlot)
    HUD_Free(s)
    box.drink := box.item ? INV_ItemName(box) : ""
    box.food := box.drink = "" and (box.label or (box.item and INV_IsKnown(box.sig)))
    return box
}

; Name of a drink, weights, training item or raw ingredient, "" = food, a skill or a style.
; Without a number only a drink is checked again: the last Spice looks like Scalar
INV_ItemName(box) {
    raw := box.label ? INV_RawName(box.sig) : ""
    if (raw != "")
        return raw
    name := INV_DrinkName(box.sig)
    if (name != "" and !box.label and (raw := INV_RawName(box.sig)) != "")
        return raw
    return name
}

; What is in the box around cx,cy: {label: orange number, item: has a name, sig: picture of the name}
INV_ReadBox(s, cx, cy, size, isSlot) {
    n := 0, y := Floor(cy + size * 0.2), yEnd := cy + size * INV_NumberEnd(isSlot)

    while (y <= yEnd) {
        x := Floor(cx - size * 0.44)

        while (x <= cx + size * 0.44) {
            if (INV_IsOrange(HUD_Px(s, x, y)))
                n++
            x++
        }

        y++
    }

    sig := INV_Signature(s, cx, cy, size, isSlot)
    return {x: Round(cx), y: Round(cy), size: size, label: n >= 10, item: (n >= 10 or IsObject(sig)), sig: sig}
}

; Where the orange number ends. Below a tile in the bag the game shows through, and an orange floor is no number
INV_NumberEnd(isSlot) {
    return isSlot ? 0.46 : 0.39
}

; ------------------------------------------------------------
; The bag
; ------------------------------------------------------------

; Items in the open inventory, above the hotbar.
INV_FindTiles(s, g) {
    tiles := [], seen := {}, top := g.y - g.size / 2
    xa := Max(0, Floor(g.x[1] - g.size / 2)), xb := Min(s.w - 1, Ceil(g.x[10] + g.size / 2))
    y := Max(0, Floor(top - 420))

    while (y < top - 20) {
        now := {}

        for _, r in INV_Runs(s, y, xa, xb, Floor(g.size * 0.78), Ceil(g.size * 1.05)) {
            covered := false
            for _, t in tiles
                if (Abs(t.x - (r[1] + r[2]) / 2) < g.size * 0.6 and y < t.top + g.size)
                    covered := true
            if (covered)
                continue

            key := Round(r[1] / 4), prev := seen[key] ? seen[key] : seen[key - 1] ? seen[key - 1] : seen[key + 1]
            if (!prev) {
                now[key] := y
                continue
            }

            size := r[2] - r[1] + 3
            box := INV_ReadBox(s, (r[1] + r[2]) / 2, prev + size / 2 - 2, size, false)
            box.top := prev
            tiles.Push(box)
        }

        seen := now, y += 4
    }

    ; in reading order: row by row, left to right
    out := []

    for _, t in tiles {
        if (!t.item)
            continue

        at := out.Length() + 1
        while (at > 1 and (t.y < out[at - 1].y - g.size / 2 or (Abs(t.y - out[at - 1].y) <= g.size / 2 and t.x < out[at - 1].x)))
            at--
        out.InsertAt(at, t)
    }

    return out
}
