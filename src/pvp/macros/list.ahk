; ============================================================
; pvp/macros/list.ahk
; All PvP macros. A new one is one more line here with the next free key (F1 to F8),
; plus its own file next to this one.
; hot = the hotkeys in that file, KeysSet switches them. Never #If there, see core/keys.ahk.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

global Macros := [{id: "Speed", name: "Fast M1", about: "Hold left click to punch fast", key: "F2", on: 0, hot: ["~$LButton"]}
    , {id: "AutoRun", name: "Auto Run", about: "Hold W to run right away", key: "F3", on: 0, hot: ["*$sc011", "*$sc011 up"]}]
