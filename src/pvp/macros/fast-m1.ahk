; ============================================================
; pvp/macros/fast-m1.ahk
; Hold the left mouse button and it clicks as fast as it can.
; Called Speed before, the settings still use that name.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

SpeedReady() {
    Return Macros[1].on and RobloxFront()
}

#IfWinActive ahk_exe RobloxPlayerBeta.exe
~$LButton::
    While (GetKeyState("LButton", "P") and SpeedReady()) {
        Click
        Sleep, 3
    }
Return
#IfWinActive
