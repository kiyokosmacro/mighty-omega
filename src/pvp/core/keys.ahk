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

BuildKeys:
    Hotkey, If, RobloxFront()
    For i, m in Macros
        If (m.key != "None")
            Hotkey, % "*" m.key, ToggleKey, On UseErrorLevel
    Hotkey, If
Return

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
    Hotkey, If, RobloxFront()
    If (m.key != "None")
        Hotkey, % "*" m.key, Off, UseErrorLevel
    m.key := key
    If (key != "None")
        Hotkey, % "*" key, ToggleKey, On UseErrorLevel
    Hotkey, If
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

; Hotkey, If in BuildKeys only works when this line is somewhere in the code
#If RobloxFront()
#If
