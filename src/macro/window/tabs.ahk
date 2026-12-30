; ============================================================
; macro/window/tabs.ahk
; Shows one page and hides the others.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

TabLetters(Tab) {
    Return {Treadmill: "T", Weight: "W", StrikePower: "SP", StrikeSpeed: "SS", Durability: "d", Extras: "ex", Muscle: "mu", Run: "ru", Settings: "m", Home: "ho", Dev: "dv", Auto: "au", Plan: "pl", Money: "mo"}[Tab]
}

HideOthers(Tab) {
    for _, t in ["Treadmill", "Weight", "StrikePower", "StrikeSpeed", "Durability", "Extras", "Muscle", "Run", "Settings", "Home", "Dev", "Auto", "Plan", "Money"]
        If (t != Tab)
            HideTab(t)
    DrawWhole(Tab != "Plan")
}

; The window is drawn completely before it is shown (0x2000000), or it flashes when a page changes. On the plan page it is the other
; way round: there the lines were empty for a moment while scrolling
DrawWhole(on) {
    global MainHwnd
    now := DllCall("GetWindowLong", "Ptr", MainHwnd, "Int", -20, "UInt"), new := on ? now | 0x2000000 : now & ~0x2000000
    If (new != now)
        DllCall("SetWindowLong", "Ptr", MainHwnd, "Int", -20, "UInt", new)
}

HideTab(Tab) {
    v := TabLetters(Tab)
    Loop, % Tab = "Plan" ? 78 : 43
    {
        GuiControl, Hide, % v A_Index
    }
}

ShowTab(Tab) {
    v := TabLetters(Tab)
    Loop, 43
    {
        GuiControl, Show, % v A_Index
    }
}
