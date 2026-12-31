; ============================================================
; macro/core/keys.ahk
; K pauses, J closes.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Hotkeys
; ------------------------------------------------------------

; vk4B = K, vk4A = J, on every keyboard, also when it has other letters (Russian)
; A held key comes again and again, only the first one counts. The 1 pauses the training and not this label, so K works again in the pause
~vk4B::
    If (KeyHeld)
        Return
    KeyHeld := true, KeyCounts := KeysCount()
    If (KeyCounts)
        Pause, Toggle, 1
Return
~vk4B up::
    KeyHeld := false
    If (BrokeWait) { ; Auto waits for money: K tries again right away. The K that pauses is off then
        If (KeysCount())
            BrokeWait := false
        Return
    }
    If (!KeyCounts)
        Return

    KeyCounts := false
    Func("AU_LockPause").Call(A_IsPaused) ; Auto runs away: a pause gives the keyboard and mouse back
    TrayIcon(true)
    If (!A_IsPaused and !KWait) ; the first K starts the training, that is a message in Discord
        WH_Hello()
    If (A_IsPaused and RunOn) { ; paused while running in place: let go of the keys, the macro presses them again after it
        Sendinput, % sw("w", "up")sw("s", "up")sw("left", "up")sw("right", "up")sw("a", "up")sw("d", "up")sw("o", "up")
        RunOn := false
    }
    If (A_IsPaused and DuraOn) ; paused during durability: stop it, or it kills you
        Click
Return
~vk4A::
    If (!KeysCount() or OthersTrain() or RD_Stay(true)) ; OthersTrain: J is for AutoCook now
        Return
    If (DuraOn)
        Click
ExitApp

; After Done: stands still until the first K. That is no pause for the user, so the icon does not turn grey
WaitForK:
    KWait := true
    Pause
    KWait := false

    ; the bars can not be read: says why once and waits for K again. After that it starts anyway, so nobody is locked out
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    PlayHwnd := HUD_Window() ; the one he trains on, for Exit Roblox
    If (HUD_CanSee())
        Return
    If (SeeAsked) {
        Notify("Still can not read your HP and stamina")
        Return
    }

    SeeAsked := true
    Notify("Can not read your HP and stamina")
    KeyK(false) ; K does nothing while the box is open
    MsgBox, 262192, Kiyoko's Mighty Omega Macro, Can not read your HP and stamina.`n`nAre you in the game and not in a menu? Close the chat if it is over your bars, and turn off NVIDIA game filters, ReShade, shaders and HDR.`n`nAfter that press K again.
    KeyK(true)
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Notify("Press on K to continue")
Goto, WaitForK

; Every way of closing ends here. A key that is still down stays down for Windows, then he keeps running after the macro is gone
LetGo() {
    global ClipOn
    If (KWait) ; nothing was pressed yet
        Return
    If (IsObject(ClipOn)) ; closed in the middle of a fight: end the video too
        ClipPress("stop")

    keys := ""
    for _, key in ["w", "s", "a", "d", "left", "right", "o", "t", "Space"]
        keys .= sw(key, "up")
    SendInput, %keys%
    If (GetKeyState("LButton"))
        SendInput, {LButton up}
}
