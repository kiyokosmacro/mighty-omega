; ============================================================
; pvp/core/keys.ahk
; The keys F1 to F8 that switch the macros.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; In the game
; ------------------------------------------------------------

; $ and not *: with Shift, Ctrl or Alt the key belongs to Roblox (Shift + F2). Other keys like W can be held

BuildKeys:
    Hotkey, IfWinActive, ahk_exe RobloxPlayerBeta.exe
    For i, m in Macros
        If (m.key != "None")
            Hotkey, % "$" m.key, ToggleKey, On UseErrorLevel
    Hotkey, IfWinActive
    KeysSet()
Return

; Switches the hotkeys of every macro. Not with #If: then Windows waits for an answer of this script at every key and click,
; and while it is busy clicking the mouse stands still for 0.3 s and the camera jumps
KeysSet() {
    Hotkey, IfWinActive, ahk_exe RobloxPlayerBeta.exe
    For i, m in Macros {
        If (m.key != "None")
            Hotkey, % "$" m.key, % Paused ? "Off" : "On", UseErrorLevel
        For _, k in m.hot
            Hotkey, %k%, % m.on and !Paused ? "On" : "Off", UseErrorLevel
    }
    Hotkey, IfWinActive
}

; Every press switches at once. Holding the key counts as one press
ToggleKey:
    ThisKey := SubStr(A_ThisHotkey, 2)
    For i, m in Macros
        If (m.key = ThisKey)
            SetMacro(i, !m.on, true)
    KeyWait, %ThisKey%
Return

; ------------------------------------------------------------
; Picking another key
; ------------------------------------------------------------

; Another key
KeyPick:
    i := RegExReplace(A_GuiControl, "\D")
    GuiControlGet, got, 1:, Key%i%
    Why := KeyWrong(got, i)
    If (Why = "")
        SetKey(i, got)
    Else
        GuiControl, 1:ChooseString, Key%i%, % Macros[i].key
    NoteBusy := Why != ""
    ShowTitle(Why)
    SetTimer, NoteOff, -2500
Return

NoteOff:
    NoteBusy := false
    ShowState()
Return

; Why this key can not be used, or ""
KeyWrong(key, i) {
    If (key = "None") ; only the checkbox switches it
        Return
    If !RegExMatch(key, "^F[1-8]$") ; the game, the chat, Roblox or Windows need the others
        Return "Pick a key from F1 to F8"
    For n, m in Macros
        If (n != i and m.key = key)
            Return m.name " has that key already"
}

SetKey(i, key) {
    m := Macros[i]
    Hotkey, IfWinActive, ahk_exe RobloxPlayerBeta.exe
    If (m.key != "None")
        Hotkey, % "$" m.key, Off, UseErrorLevel
    m.key := key
    If (key != "None")
        Hotkey, % "$" key, ToggleKey, On UseErrorLevel
    Hotkey, IfWinActive
    KeysSet()
    IniWrite, %key%, %Ini%, % m.id, Key
}

; ------------------------------------------------------------
; The list
; ------------------------------------------------------------

; A list that was closed keeps the focus: Windows draws a dotted box in it and the mouse wheel changes the key.
; So the focus goes to a checkbox, there is nothing to see on those
ListClosed(wParam) {
    If (wParam >> 16 = 8) ; CBN_CLOSEUP, only the key lists send it
        SetTimer, FocusAway, -1
}

FocusAway:
    GuiControl, 1:Focus, % "Box" TopRow * 2 + 1
Return

