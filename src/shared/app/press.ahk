; ============================================================
; shared/app/press.ahk
; Pressing keys in the game.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

sw(key, state = "") {
    If (state != "up" and !HUD_Front()) ; never types into another window
        Return ""

    ; Roblox goes by the place of a key, not by its letter: on a French keyboard Z is where W is here. So always the places of an English one
    static place := {w: 0x11, a: 0x1E, s: 0x1F, d: 0x20, q: 0x10, e: 0x12, r: 0x13, t: 0x14, i: 0x17, o: 0x18, "``": 0x29}
    If (InStr(key, "Wheel") = 1) ; has no place on the keyboard
        Return "{" key " " state "}"
    If key is digit
        code := key = 0 ? 0x0B : key + 1
    Else
        code := place.HasKey(key) ? place[key] : GetKeySC(key)
    Return "{" Format("sc{:x}", code) " " state "}"
}

; K and J only count in Roblox and in our own windows, not while somebody types in Discord or in one of our boxes.
; KeysLocked = Auto runs away and holds the keyboard, then they count everywhere
KeysCount() {
    global KeysLocked
    If (KeysLocked or WinActive("ahk_exe RobloxPlayerBeta.exe"))
        Return true

    WinGet, front, PID, A
    If (front != DllCall("GetCurrentProcessId"))
        Return false
    ControlGetFocus, box, A
    Return InStr(box, "Edit") != 1
}

; Turns K on or off. The button in the log looks at KeyOn
KeyK(on) {
    global KeyOn := on
    Hotkey, ~vk4B, % on ? "On" : "Off"
}
