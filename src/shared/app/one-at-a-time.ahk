; ============================================================
; shared/app/one-at-a-time.ahk
; Kiyoko's Macro and AutoCook both need the mouse, so only one of them works at a time.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Says that this app works now, PvP pauses then too. Windows takes the mark away when the app closes or crashes
TrainingMark(on) {
    global TrainingMine
    static h := 0
    If (on and !h)
        h := DllCall("CreateMutex", "Ptr", 0, "Int", 0, "Str", "KiyokoTraining", "Ptr")
    Else If (!on and h)
        DllCall("CloseHandle", "Ptr", h), h := 0
    TrainingMine := h != 0
}

; Does the other app work? For J also a moment later: J closes the other one, and a held key comes again and again,
; that must not close this one too. LogHover asks 10 times a second, so it always knows
OthersTrain() {
    global TrainingMine
    static last := -10000
    If (TrainingMine)
        Return false
    If (UP_Training())
        last := A_TickCount
    Return A_TickCount - last < 1500
}
