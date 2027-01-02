; ============================================================
; pvp/macros/auto-run.ahk
; Press W once and it double taps W for you, so you run right away.
; Hold it to keep running. The times are measured in the game.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

AutoRunReady() {
    Return Macros[2].on and RobloxFront()
}

; sc011 = the place of W, so it works on every keyboard
#IfWinActive ahk_exe RobloxPlayerBeta.exe
*$sc011::AutoRunStep("down")
*$sc011 up::AutoRunStep("up")
#IfWinActive

AutoRunNext:
    AutoRunStep("")
Return

; part: 0 nothing, 1 waits for the first tap, 2 first tap, 3 the gap, 4 running,
; 5 W is held but this is not our run: only looks when it is let go
AutoRunStep(key) {
    static part := 0, due := 0, second := 0, began := -9999, ended := -9999, last := 0, was := false, next := false

    ; timers come late, so they start early and the last bit is waited here
    If (key = "" and part and part < 4)
        While (AutoRunClock() < due)
            DllCall("Sleep", "UInt", 1)

    now := AutoRunClock(), held := key != "up" and GetKeyState("sc011", "P")

    If (!AutoRunReady()) {
        ; switched off while W is still held: he goes on like without the macro
        stay := part and held and RobloxFront()
        If (part) {
            AutoRunArrow(false), ended := now
            If (part != 5 or !stay)
                AutoRunKey(stay)
        }
        part := stay ? 5 : 0, was := next := false
        If (stay)
            SetTimer, AutoRunNext, -20
        Return
    }

    ; switched on while W is held already: nothing until the next press
    If (!part and key = "down" and GetKeyState("sc011"))
        part := 5
    If (part = 5 and held) {
        was := true
        SetTimer, AutoRunNext, -20
        Return
    }
    If (part = 5 or (!part and key = "up" and GetKeyState("sc011"))) { ; Windows may not tell the game that W is up, so this does
        part := 0, was := false, ended := now, AutoRunKey(false)
        Return
    }

    again := key = "down" and !was ; Windows repeats a key that is held, that is no new press
    If (key != "")
        was := key = "down"

    If (again)
        apart := now - last, last := now

    If (key = "down" and part) { ; every press is a run of its own, only a double tap by hand counts as one
        If (!again or part < 4 or apart <= 200)
            Return
        next := true
    }
    If (key = "up" and part and part < 4) ; a short press gets its run too
        Return

    If (part = 4) {
        If (held and !next) {
            SetTimer, AutoRunNext, -100
            Return
        }
        If (now - began < 100) { ; a run is never shorter than this
            SetTimer, AutoRunNext, % -Max(1, began + 100 - now)
            Return
        }
        ended := now, part := 0, AutoRunKey(false)
        If (!next)
            Return
        next := false, key := "down"
    }

    If (key = "down") {
        ; the game ignores the second tap less than 230 ms after the last run or 285 ms after it began,
        ; and a first tap less than 200 ms after the run began spoils it
        ready := Max(ended + 235, began + 300)
        first := Max(now, ready - 160, began + 205), second := Max(first + 85, ready)
        part := 1, due := first
        If (due > now) {
            AutoRunArrow(true), AutoRunWait(due)
            Return
        }
    }

    If (part = 1) {
        part := 2, AutoRunArrow(false), AutoRunKey(true)
        AutoRunWait(due := Max(second - 42, now + 40))
    } Else If (part = 2) {
        part := 3, AutoRunKey(false), AutoRunArrow(true)
        AutoRunWait(due := Max(second, now + 40))
    } Else If (part = 3) {
        part := 4, began := now, AutoRunArrow(false), AutoRunKey(true)
        SetTimer, AutoRunNext, -100
    }
}

; Comes back a bit before that time
AutoRunWait(time) {
    SetTimer, AutoRunNext, % -Max(1, Floor(time - AutoRunClock() - 20))
}

AutoRunClock() {
    static ticks := 0
    If (!ticks) {
        OnExit("AutoRunLetGo")
        DllCall("QueryPerformanceFrequency", "Int64*", ticks)
        DllCall("winmm\timeBeginPeriod", "UInt", 1) ; or Sleep 1 takes 16 ms
    }
    DllCall("QueryPerformanceCounter", "Int64*", count)
    Return count * 1000 / ticks
}

AutoRunKey(down) {
    AutoRunSend("sc011", down)
}

; The up arrow walks too, so he already moves while W has to be up
AutoRunArrow(down) {
    static is := false
    If (down != is)
        is := down, AutoRunSend("sc148", down)
}

AutoRunSend(key, down) {
    SetKeyDelay, -1, -1
    Send, % "{Blind}{" key (down ? " down}" : " up}")
}

; No key stays down when PvP is closed
AutoRunLetGo() {
    AutoRunArrow(false)
    If (!GetKeyState("sc011", "P") and GetKeyState("sc011"))
        AutoRunKey(false)
}
