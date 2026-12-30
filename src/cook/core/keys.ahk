; ============================================================
; cook/core/keys.ahk
; K pauses, J closes.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; vk4B = K, vk4A = J, on every keyboard, also when it has other letters
~vk4B::
    If (KeyHeld) ; a held key comes again and again
        Return
    KeyHeld := true
    If (KeysCount())
        Pause, Toggle, 1 ; 1 = pauses the cooking and not this label
Return
~vk4B up::
    KeyHeld := false
    TrayIcon(true)
Return

~vk4A::
    If (!KeysCount() or OthersTrain()) ; J is for Kiyoko's Macro now
        Return
ExitApp

; Every way of closing ends here
LetGo() {
    If (Cooking = "" or KWait) ; nothing was pressed yet
        Return
    SendInput, % sw("e", "up")
    If (GetKeyState("LButton"))
        SendInput, {LButton up}
}
