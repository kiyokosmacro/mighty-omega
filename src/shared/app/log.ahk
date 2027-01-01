; ============================================================
; shared/app/log.ahk
; The log in the bottom right.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Building it
; ------------------------------------------------------------

BuildLog:
    ; The log in the bottom right. Small: clicks go through it. Mouse on it for half a second: it grows and can be scrolled
    Gui, 2:Font, cBlack, Consolas
    Gui, 2:+AlwaysOnTop -DPIScale -Caption +Border +HwndLogHwnd +E0x8080020 ; never takes the focus from Roblox, clicks go through
    Gui, 2:Add, Text, x6 y5 w214 h14, %LogName%
    Gui, 2:Add, Progress, x0 y22 w360 h1 Background646464
    Gui, 2:Add, Text, x6 y26 w214 h14 vLogFat Hidden
    Gui, 2:Add, Progress, x0 y43 w360 h1 Background646464 vLogFatLine Hidden
    Gui, 2:Add, Edit, x2 y26 w217 h42 +Multi -VScroll ReadOnly -E0x200 vLogSmall
    Gui, 2:Add, Edit, x2 y26 w355 h157 +Multi +VScroll ReadOnly -E0x200 vLogBig HwndLogBigHwnd Hidden
    global FatigueStuck := false, FatigueNeed := 0.01, LogLines := [], LogOpen := false, LogFatOn := false
    Gui, 2:Show, NA Hide w221 h70, %LogTitle%
    DllCall("SetLayeredWindowAttributes", "Ptr", LogHwnd, "UInt", 0, "UChar", 255, "UInt", 2) ; without this it stays invisible

    ; the buttons are their own small window on top of it, because clicks go through the log
    Gui, LogKeys:Font, cBlack, Consolas
    Gui, LogKeys:+Owner2 +AlwaysOnTop -DPIScale -Caption +ToolWindow +HwndLogKeysHwnd +E0x8080000
    Gui, LogKeys:Add, Text, x0 y0 w70 h16 +Border Center 0x200 vLogKeyK gLogKeyPause c999999, Start K
    Gui, LogKeys:Add, Text, x73 y0 w45 h16 +Border Center 0x200 gLogKeyStop, Stop J
    Gui, LogKeys:Show, NA Hide w118 h16
    DllCall("SetLayeredWindowAttributes", "Ptr", LogKeysHwnd, "UInt", 0, "UChar", 255, "UInt", 2) ; like the log, else it can stay black
    OnMessage(0x201, Func("LogKeyDown"))
    UI_Fit(LogHwnd), UI_Fit(LogKeysHwnd)
    LogLayout()
    Gui, 2:Show, NA

    ; a Windows timer, because the ones of AHK stand still while the macro is paused with K
    DllCall("SetTimer", "Ptr", LogHwnd, "Ptr", 7, "UInt", 100, "Ptr", RegisterCallback("LogHover"))
Return

; ------------------------------------------------------------
; Buttons
; ------------------------------------------------------------

LogKeyPause:
    If (LogFakeClick or !LogKeyOn)
        Return
    If (BrokeWait) { ; Auto waits for money
        BrokeWait := false
        Return
    }
    If (KWait) { ; the start. Some need the mouse on a certain place, it can not be there and on this button
        If (StartMouse != "") {
            Notify("Put your mouse on " StartMouse ", then press K")
            Return
        }
        Gosub, TrayPause
        Func("WH_Hello").Call()
        Return
    }
    If (!A_IsPaused)
        Func("TrayDuraOff").Call()
    Gosub, TrayPause
Return

LogKeyStop:
    If (LogFakeClick)
        Return
    Func("TrayDuraOff").Call()
    Gosub, % IsLabel("TrayClose") ? "TrayClose" : "GuiClose"
Return

; A click of the macro itself in that corner must not press them, AutoHotkey marks its own clicks
LogKeyDown(wParam, lParam, msg, hwnd) {
    global LogKeysHwnd, LogFakeClick
    If (DllCall("GetParent", "Ptr", hwnd, "Ptr") = LogKeysHwnd)
        LogFakeClick := DllCall("GetMessageExtraInfo", "Ptr") != 0
}

; What the first one says: always what K does right now, light grey while it does nothing. A new state has to stay for a moment, a hotkey can look like the end of a pause
LogKeyLook() {
    global LogKeysHwnd, LogKeyK, LogKeyOn, KWait, KeyOn, BrokeWait, TrayStopped
    static was := "Start K|0", looks := 0
    text := BrokeWait ? "Try now K" : KWait ? "Start K" : A_IsPaused ? "Continue K" : "Pause K"
    on := BrokeWait or (KeyOn and !TrayStopped) ? 1 : 0

    If (text "|" on = was) {
        looks := 0
        Return
    }
    If (++looks < 3)
        Return

    was := text "|" on, looks := 0, LogKeyOn := on
    Gui, LogKeys:Font, % on ? "cBlack" : "c999999" ; not Disabled, Windows draws that with a white shadow
    GuiControl, LogKeys:Font, LogKeyK
    UI_Fit(LogKeysHwnd)
    GuiControl, LogKeys:, LogKeyK, %text%
}

; ------------------------------------------------------------
; Writing
; ------------------------------------------------------------

Notify(NewMessage) {
    global LogLines, LogOpen
    last := LogLines[LogLines.Length()], plain := RegExReplace(NewMessage, "[0-9]+")
    If (last and last.text = NewMessage)
        last.times++
    Else If (last and last.plain = plain and plain != NewMessage) ; only a number changed: same line
        last.text := NewMessage, last.times := 1
    Else
        LogLines.Push({at: A_Hour ":" A_Min ":" A_Sec, text: NewMessage, plain: plain, times: 1})
    If (LogLines.Length() > 300)
        LogLines.RemoveAt(1)
    LogShow()
}

; Writes the lines in the small or the big box. The big one stays where it was when you scrolled up
LogShow(opened := false) {
    global LogLines, LogOpen, LogSmall, LogBig, LogBigHwnd

    all := "", from := LogOpen ? 1 : Max(1, LogLines.Length() - 2)

    Loop, % LogLines.Length() - from + 1
    {
        line := LogLines[from + A_Index - 1]
        all .= (A_Index > 1 ? "`n" : "") (LogOpen ? line.at "  " : "") line.text (line.times > 1 ? " x" line.times : "")
    }

    If (!LogOpen) {
        GuiControl, 2:, LogSmall, %all%
        GuiControlGet, h, 2:Hwnd, LogSmall
        SendMessage, 0x115, 7, 0,, ahk_id %h%
        Return
    }

    VarSetCapacity(si, 28, 0), NumPut(28, si, 0, "UInt"), NumPut(7, si, 4, "UInt")
    DllCall("GetScrollInfo", "Ptr", LogBigHwnd, "Int", 1, "Ptr", &si)
    atEnd := opened or NumGet(si, 20, "Int") + NumGet(si, 16, "UInt") > NumGet(si, 12, "Int")
    SendMessage, 0xCE, 0, 0,, ahk_id %LogBigHwnd%
    top := ErrorLevel
    SendMessage, 0xB, 0, 0,, ahk_id %LogBigHwnd% ; no flashing while it changes
    GuiControl, 2:, LogBig, %all%
    If (atEnd)
        SendMessage, 0x115, 7, 0,, ahk_id %LogBigHwnd%
    Else
        SendMessage, 0xB6, 0, top,, ahk_id %LogBigHwnd%
    SendMessage, 0xB, 1, 0,, ahk_id %LogBigHwnd%
    DllCall("InvalidateRect", "Ptr", LogBigHwnd, "Ptr", 0, "Int", 1)
}

; The body fatigue has its own line at the top
LogFatigue(now, limit) {
    global LogFatOn, LogFat, LogFatLine
    global WebFatigue := now
    GuiControl, 2:, LogFat, % "Body fatigue " Round(now, 2) " / " (limit = Round(limit) ? Round(limit) : Round(limit, 2)) "%"
    If (!LogFatOn) {
        LogFatOn := true
        GuiControl, 2:Show, LogFat
        GuiControl, 2:Show, LogFatLine
        LogLayout()
    }
}

; ------------------------------------------------------------
; Size and mouse
; ------------------------------------------------------------

; Bottom right above the taskbar, big or small
LogLayout() {
    global LogHwnd, LogOpen, LogFatOn, LogSmall, LogBig, LogAt, LogKeysHwnd
    top := LogFatOn ? 47 : 26, w := LogOpen ? 360 : 223, tall := (LogOpen ? 157 : 42) + 4 ; 2 for the frame
    GuiControl, % "2:Move", % LogOpen ? "LogBig" : "LogSmall", % "y" top
    GuiControl, % "2:" (LogOpen ? "Show" : "Hide"), LogBig
    GuiControl, % "2:" (LogOpen ? "Hide" : "Show"), LogSmall
    LogAt := LogBottom()
    WinSet, ExStyle, % LogOpen ? "-0x20" : "+0x20", ahk_id %LogHwnd%
    DllCall("SetWindowPos", "Ptr", LogHwnd, "Ptr", -1, "Int", A_ScreenWidth - w, "Int", LogAt - top - tall, "Int", w, "Int", top + tall, "UInt", 0x10)
    DllCall("SetWindowPos", "Ptr", LogKeysHwnd, "Ptr", -1, "Int", A_ScreenWidth - 122, "Int", LogAt - top - tall + 4, "Int", 0, "Int", 0, "UInt", 0x51)
}

; Where the log ends: the taskbar, or the log of the other app (LogAbove) when that one is open, then it stands on top of it
LogBottom() {
    If (LogAbove != "" and WinExist(LogAbove " ahk_class AutoHotkeyGUI")) {
        WinGetPos,, y
        Return y - 4
    }
    WinGetPos,,,, bar, ahk_class Shell_TrayWnd
    Return A_ScreenHeight - (bar ? bar : 0)
}

LogCursor(ByRef x, ByRef y) {
    VarSetCapacity(pt, 8, 0), DllCall("GetCursorPos", "Ptr", &pt), x := NumGet(pt, 0, "Int"), y := NumGet(pt, 4, "Int")
}

; 10 times a second. Opens only for a mouse that moves on it: the macro jumps to a place and stays there
LogHover() {
    global LogHwnd, LogOpen, LogAt
    static since := 0, moved := false, lx := 0, ly := 0

    If (IsFunc("WH_PauseCheck")) ; AutoCook has no Discord
        Func("WH_PauseCheck").Call(), Func("RS_Mark").Call()
    Func("AU_LockCheck").Call() ; only Auto has it
    TrayIcon(), OthersTrain(), LogKeyLook()
    If (LogBottom() != LogAt) ; the other log opened, closed or grew
        LogLayout()
    LogCursor(x, y), VarSetCapacity(rc, 16, 0), DllCall("GetWindowRect", "Ptr", LogHwnd, "Ptr", &rc)

    If (x < NumGet(rc, 0, "Int") or x >= NumGet(rc, 8, "Int") or y < NumGet(rc, 4, "Int") or y >= NumGet(rc, 12, "Int")) {
        since := 0, moved := false
        If (LogOpen) {
            LogOpen := false
            LogLayout(), LogShow()
        }

        Return
    }

    If (!LogOpen and x >= NumGet(rc, 8, "Int") - 122 and y < NumGet(rc, 4, "Int") + 22) { ; on the buttons: it does not grow, or they move away
        since := 0, moved := false
        Return
    }

    If (!since)
        since := A_TickCount
    Else If (Abs(x - lx) + Abs(y - ly) >= 2)
        moved := true
    lx := x, ly := y
    If (!LogOpen and moved and A_TickCount - since >= 500) {
        LogOpen := true
        LogShow(true), LogLayout(), LogShow(true)
    }
}
