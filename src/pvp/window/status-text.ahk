; ============================================================
; pvp/window/status-text.ahk
; The short text in the game, like "Fast M1 ON".
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

BuildToast:
    ; the short text in the game: no focus, clicks go through it
    Gui, Toast:+AlwaysOnTop -Caption +Border +ToolWindow -DPIScale +HwndToastHwnd +E0x8080020
    Gui, Toast:Font, s12 Bold cBlack, Consolas
    Gui, Toast:Add, Text, x0 y6 w150 h20 Center vToastText
    UI_Fit(ToastHwnd)
    Gui, Toast:Show, Hide w150 h32
    DllCall("SetLayeredWindowAttributes", "Ptr", ToastHwnd, "UInt", 0, "UChar", 255, "UInt", 2) ; without this it stays invisible
Return

; "Fast M1 ON" at the top of the game for a second. A new text takes the place of the old one
Toast(text) {
    global ToastHwnd
    WinGet, hwnd, ID, ahk_exe RobloxPlayerBeta.exe
    If (!hwnd)
        Return
    VarSetCapacity(rc, 16, 0), VarSetCapacity(pt, 8, 0)
    DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &rc), DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", &pt)

    ; left click held at this moment starts the fast clicking in the middle of this: then the text stayed empty and never went away.
    ; So nothing may come in between, and it is drawn right here and not later
    was := A_IsCritical
    Critical
    SetTimer, ToastOff, -1000

    ; clicks go through it (0x20) only when it is drawn. Before that Windows draws our own window under it again and again,
    ; thousands of times: the text stays empty and no timer runs anymore. No Gui, +E here, that wants it drawn again
    DllCall("SetWindowLong", "Ptr", ToastHwnd, "Int", -20, "Int", DllCall("GetWindowLong", "Ptr", ToastHwnd, "Int", -20) & ~0x20)
    GuiControl, Toast:, ToastText, %text%
    Gui, Toast:Show, % "NA x" NumGet(pt, 0, "Int") + (NumGet(rc, 8, "Int") - 150) // 2 " y" NumGet(pt, 4, "Int") + Round(NumGet(rc, 12, "Int") * 0.10)
    DllCall("RedrawWindow", "Ptr", ToastHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185) ; now, with everything in it
    DllCall("SetWindowLong", "Ptr", ToastHwnd, "Int", -20, "Int", DllCall("GetWindowLong", "Ptr", ToastHwnd, "Int", -20) | 0x20)
    Critical, % was ? was : "Off"
}

ToastOff:
    Gui, Toast:Hide
Return
