; ============================================================
; macro/inventory/move/bag.ahk
; Opens the bag and drags items.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Opening
; ------------------------------------------------------------

; How many slots are shown, and how bright the area above them is (an open inventory darkens it).
INV_State() {
    s := HUD_GrabUI()
    if (!s)
        return {count: 0, light: 0}
    g := INV_FindSlots(s), sum := 0, n := 0
    y := Round((g ? g.y : s.h - 74) - 61), x := Max(0, s.w // 2 - 300)
    while (x < s.w and x < s.w // 2 + 300) {
        c := HUD_Px(s, x, y), sum += (c >> 16) + ((c >> 8) & 255) + (c & 255), n++, x += 6
    }
    HUD_Free(s)
    return {count: g ? g.count : 0, light: sum / n / 3}
}

INV_Toggle(wait := 300) {
    Sendinput, % sw("``")
    Sleep, %wait%
}

INV_Open() {
    a := INV_State()

    Loop, 2
    {
        INV_Toggle(100)

        Loop, 10  ; it is usually open right away, give it up to a second
        {
            b := INV_State()

            ; only an open inventory shows empty slots
            if (b.count = 10 and a.count < 10) {
                Sleep, 80  ; the items show a moment later
                return true
            }

            ; 10 slots both times: all are full, so go by the brightness
            if (a.count = 10 and b.count = 10 and (a.light < 25 or b.light < a.light * 0.88)) {
                Sleep, 200  ; on a dark spot this can not be seen, so give it time
                return true
            }

            if ((a.count = 10 and b.count < 10) or b.light > a.light * 1.12)  ; it was open and we closed it
                break
            if (A_Index = 10) {
                INV_Toggle()  ; not sure it opened: never leave it open
                return false
            }

            Sleep, 80
        }

        a := b
    }

    return false
}

; Opens the inventory and looks if all 10 slots are empty. false = no, or not sure.
INV_NoItems() {
    if (!HUD_ShiftLock(false) or !INV_Open())
        return false
    v := INV_Look(), none := IsObject(v)
    if (v)
        for _, box in v.slots
            if (box.item)
                none := false
    INV_Toggle()
    return none
}

; ------------------------------------------------------------
; Dragging
; ------------------------------------------------------------

INV_Drag(hwnd, x1, y1, x2, y2, again := false) {  ; again = the game missed the first one, so a bit slower
    c := HUD_Client(hwnd), old := A_CoordModeMouse, k := 1 + 0.4 * (INV_DragPace() + (again ? 1 : 0))
    if (!HUD_Front())
        return

    ui := HUD_UI()
    if (ui != 1)
        x1 := Round(x1 * ui), y1 := Round(y1 * ui), x2 := Round(x2 * ui), y2 := Round(y2 * ui)
    CoordMode, Mouse, Screen
    MouseMove, % c.x + x1 - 4, % c.y + y1, 0
    Sleep, % Round(15 * k)
    MouseMove, % c.x + x1, % c.y + y1, 0
    Sleep, % Round(30 * k)
    Click, Down
    Sleep, % Round(40 * k)

    Loop, 4  ; a few steps on the way, one big jump is not seen as dragging
    {
        MouseMove, % c.x + x1 + (x2 - x1) * A_Index // 4, % c.y + y1 + (y2 - y1) * A_Index // 4, 0
        Sleep, % Round(15 * k)
    }

    Sleep, % Round(45 * k)
    Click, Up
    Sleep, 50
    CoordMode, Mouse, %old%
}

; How much slower the drags are, 0 to 3. One more each time a second, slower try worked
INV_DragPace(add := 0) {
    static pace := 0
    return pace := Min(3, pace + add)
}

; Items fill the inventory from the top left, so look for room from the bottom right.
INV_FreeSpot(v) {
    y := v.g.y - v.g.size / 2 - 20 - v.g.size

    Loop, 4
    {
        i := 10

        while (i >= 1) {
            free := true
            for _, t in v.tiles
                if (Abs(t.x - v.g.x[i]) < v.g.size and Abs(t.y - y) < v.g.size)
                    free := false
            if (free)
                return {x: v.g.x[i], y: Round(y)}

            i--
        }

        y -= v.g.size + 8
    }

    return {x: v.g.x[10], y: Round(v.g.y - v.g.size / 2 - 40)}
}

; Moves everything that is not wanted out of slots first-last, into the bag.
; The game does NOT swap items: a slot has to be empty before something can go in.
; keep = drink that may stay on its slot (home). v is read again at the end.
INV_ClearSlots(ByRef v, first, last, keep := "", home := 2) {
    hwnd := HUD_Window()

    Loop, 3  ; again for the ones that did not move
    {
        spot := INV_FreeSpot(v), moved := 0, i := first

        while (i <= last) {
            box := v.slots[i]
            if (box.item and !box.food and !(i = home and keep != "" and box.drink = keep)) {
                INV_Drag(hwnd, v.g.x[i], v.g.y, spot.x, spot.y)
                moved++
            }

            i++
        }

        if (!moved)
            return true

        Sleep, 120
        v := INV_Look(true)
        if (!v)
            return false
    }

    return false
}
