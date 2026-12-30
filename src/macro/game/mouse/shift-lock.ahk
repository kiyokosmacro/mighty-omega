; ============================================================
; macro/game/mouse/shift-lock.ahk
; Is shift lock on, and turning it off without moving the camera.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Is it on?
; ------------------------------------------------------------

; Shift lock holds the mouse in the middle of the window. But the mouse also STAYS there
; after the lock is turned off, so being in the middle proves nothing by itself.
; IMPORTANT: with shift lock on, mouse movement TURNS THE CAMERA and the character then
; misses the bag. So the mouse is never moved to check, only put 5 pixels beside the middle.
HUD_MouseCentered() {
    hwnd := HUD_Window()
    if (!hwnd)
        return false
    c := HUD_Client(hwnd)
    return Abs(HUD_CursorX() - c.x - c.w // 2) <= 2
}

HUD_CursorX() {
    VarSetCapacity(pt, 8, 0)
    DllCall("GetCursorPos", "Ptr", &pt)
    return NumGet(pt, 0, "Int")
}

HUD_MouseBesideMiddle() {
    c := HUD_Client(HUD_Window())
    DllCall("SetCursorPos", "Int", c.x + c.w // 2 + 5, "Int", c.y + c.h // 2)
}

; Is shift lock on? The mouse is put beside the middle: pulled back = on, stays = off.
HUD_Locked() {
    HUD_MouseBesideMiddle()
    Sleep, 150
    return HUD_MouseCentered()
}

; Remembers that shift lock was checked and is off. Call with false to forget it.
HUD_KnownOff(set := "") {
    static off := false
    if (set != "")
        off := set
    return off
}

; ------------------------------------------------------------
; Switching it
; ------------------------------------------------------------

; Turns shift lock on or off, only pressing Shift when needed. Returns true on success.
; The mouse is beside the middle before Shift is pressed, so there is no jump to the
; middle that could turn the camera.
HUD_ShiftLock(on) {
    if (!on and HUD_KnownOff() and !HUD_MouseCentered())
        return true

    Loop, 3
    {
        locked := HUD_Locked()
        if (locked = on) {
            HUD_KnownOff(!on)
            return true
        }

        if (A_Index = 3)  ; 2 presses did not help, so it is back the way it started
            return false
        if (HUD_Front())
            Send, {LShift}
        Sleep, 350

        Loop, 5  ; right after equipping something the lock can come a bit later
        {
            if (!on or HUD_MouseCentered())
                break

            Sleep, 200
        }
    }
}
