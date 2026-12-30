; ============================================================
; cook/cooking/slots.ahk
; Puts the ingredients on the slots and takes new ones from the bag.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; All of them
; ------------------------------------------------------------

; Every ingredient has to be on its slot. "" = fine, else the reason why it has to stop.
; The bag only opens when something is missing
CookSlots(r) {
    If (CookReady(CookLook(), r))
        Return ""

    Notify("Setting up your slots")
    If (!HUD_ShiftLock(false))
        Return "Could not turn shift lock off. Turn it off yourself and start again."
    INV_FreeHand(0) ; what is in the hand can not be moved

    Loop, 3
    {
        If (INV_Open()) {
            lost := CookFill(r)
            INV_Toggle()
            Return lost
        }
        Sleep, 500
    }

    Return "Could not open your inventory. Are you in the game and not in a menu? NVIDIA game filters, ReShade and HDR have to be off."
}

CookReady(v, r) {
    If (!v)
        Return false
    For i, need in r.needs
        If (!CookIs(v.slots[i], need[1]))
            Return false
    Return true
}

; With the bag open. Reads the bag once and moves everything, reads it again only when something did not work
CookFill(r) {
    hwnd := HUD_Window(), tries := {}, cleared := 0

    Loop, 24
    {
        v := ""
        Loop, 6
        { ; covered for a moment
            If (IsObject(v := CookLook(true)))
                Break
            Sleep, 200
        }
        If (!v)
            Return "Could not read your inventory. NVIDIA game filters, ReShade and HDR have to be off."

        ; the game does not swap items: the slots have to be empty first
        spot := INV_FreeSpot(v), full := 0, open := []
        For i, need in r.needs {
            If (CookIs(v.slots[i], need[1]))
                Continue
            open.Push(i)
            If (v.slots[i].item)
                full := i, INV_Drag(hwnd, v.g.x[i], v.g.y, spot.x, spot.y, cleared > 0)
        }
        If (!open.Length())
            Return ""
        If (full) {
            If (++cleared > 3)
                Return "Could not empty slot " full ". Put away what is on it and start again."
            Sleep, 200
            Continue
        }

        ; the same one a second time, a bit slower, then the next: the game sometimes shows copies that can not be moved
        jobs := {}, missing := ""
        For _, i in open {
            name := r.needs[i][1], n := tries[i] ? tries[i] : 0, all := CookFind(v, name, i), from := n < 6 ? all[n // 2 + 1] : ""
            If (from)
                jobs[from.at] := {slot: i, name: name, from: from, again: Mod(n, 2) = 1}
            Else
                missing .= (missing = "" ? "" : ", ") name
        }
        If (missing != "" and !jobs.Count())
            Return "Missing: " missing

        ; from the end of the bag, then the ones before it stay where they are
        order := []
        For _, job in jobs
            order.InsertAt(1, job)
        For _, job in order {
            i := job.slot, INV_Drag(hwnd, job.from.x, job.from.y, v.g.x[i], v.g.y, job.again), box := CookLanded(v, i)
            If (box.item and !CookIs(box, job.name) and INV_Likeness(job.from.sig, box.sig) > 0.55)
                CookName(box.sig, "", false, job.name)
            If (box.item and CookIs(box, job.name))
                Continue
            tries[i] := (tries[i] ? tries[i] : 0) + 1
            If (box.item) ; something else: do not take this one again
                CookName(job.from.sig, "", true), tries[i] := 0
            Break ; look again where everything is
        }
    }

    Return "Could not put everything on your slots. Start again."
}

; ------------------------------------------------------------
; Looking
; ------------------------------------------------------------

; Like INV_Look, but without looking for the drinks and foods of Kiyoko's Macro, that takes long
CookLook(withTiles := false, count := false) {
    s := HUD_GrabUI()
    If (!s)
        Return ""

    g := INV_FindSlots(s), v := ""
    If (g) {
        v := {g: g, slots: [], tiles: []}
        Loop, 10
            v.slots.Push(g.x[A_Index] ? INV_ReadBox(s, g.x[A_Index], g.y, g.size, true) : {item: false, sig: ""})
        If (withTiles and g.count = 10)
            v.tiles := INV_FindTiles(s, g)
        If (count)
            CookCount(s, v)
    }

    HUD_Free(s)
    Return v
}

; Where it is: in the bag, or on a wrong slot. at = place in the bag, slots come after all of them
CookFind(v, name, i) {
    all := []
    For n, t in v.tiles
        If (CookIs(t, name))
            all.Push({x: t.x, y: t.y, sig: t.sig, at: n})
    For n, box in v.slots
        If (n != i and CookIs(box, name))
            all.Push({x: v.g.x[n], y: v.g.y, sig: box.sig, at: 1000 + n})
    Return all
}

; Waits until something is on the slot and gives what it is
CookLanded(v, i) {
    Loop, 14
    {
        s := HUD_GrabUI()
        If (s) {
            box := INV_ReadBox(s, v.g.x[i], v.g.y, v.g.size, true), HUD_Free(s)
            If (box.item and IsObject(box.sig))
                Return box
        }
        Sleep, 40
    }
    Return ""
}