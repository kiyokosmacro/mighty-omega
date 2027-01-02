; ============================================================
; pvp/core/training.ahk
; Does nothing while Kiyoko's Macro is training, or when Roblox is not in front.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Kiyoko's Macro holds this mutex while it trains. Windows takes it away when the macro closes or crashes
CheckTraining() {
    h := DllCall("OpenMutex", "UInt", 0x100000, "Int", 0, "Str", "KiyokoTraining", "Ptr")
    now := h != 0 or A_LastError = 5 ; 5 = it is there, but the macro runs as administrator
    If (h)
        DllCall("CloseHandle", "Ptr", h)
    If (now = Paused)
        Return
    Paused := now
    KeysSet()
    ShowState()
}

RobloxFront() {
    Return !Paused and WinActive("ahk_exe RobloxPlayerBeta.exe")
}
