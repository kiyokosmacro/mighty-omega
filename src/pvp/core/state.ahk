; ============================================================
; pvp/core/state.ahk
; Switches the macros on and off, and shows it on the icon and in the window.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; On and off
SetMacro(i, on, inGame := false) {
    m := Macros[i], m.on := on ? 1 : 0
    KeysSet()
    GuiControl, 1:, Box%i%, % m.on
    ShowState()
    IniWrite, % m.on, %Ini%, % m.id, On
    If (inGame)
        Toast(m.name (m.on ? " ON" : " OFF"))
}

ShowState() {
    global MainHwnd
    static pics := {}

    any := false
    For i, m in Macros
        any := any or m.on
    file := Logos (any and !Paused ? "logo_tray.ico" : "logo_tray_off.ico")
    Menu, Tray, Icon, %file%

    ; the taskbar keeps the picture from the start, so the window gets the new one too (0 = small, 1 = big)
    For k, size in {0: 16, 1: 32} {
        If (!pics[file, k])
            pics[file, k] := DllCall("LoadImage", "Ptr", 0, "Str", file, "UInt", 1, "Int", size, "Int", size, "UInt", 0x10, "Ptr")
        DllCall("SendMessage", "Ptr", MainHwnd, "UInt", 0x80, "Ptr", k, "Ptr", pics[file, k])
    }

    GuiControl, % "1:+c" (Paused ? "C77700" : any ? "2E9E44" : "808080"), Status
    GuiControl, 1:, Status, % Paused ? "PAUSED" : any ? "ON" : "OFF"
    If (!NoteBusy)
        ShowTitle(Paused ? "paused while a macro runs" : "")
}
