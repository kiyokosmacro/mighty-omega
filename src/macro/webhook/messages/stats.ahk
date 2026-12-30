; ============================================================
; macro/webhook/messages/stats.ahk
; The summary of 24 hours, the message for a forgotten pause and the one for a new version.
; The numbers are in a file, so closing the macro does not lose them.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; 24 hours
; ------------------------------------------------------------

; The summary of 24 hours. The numbers are in a file, so closing the macro or another training does not lose them
WH_Count(section, key, add := 1) {
    global WH_S
    part := key = "Sleeping" ? key : section = "Count" ? key : section  ; for the totals of this run
    WH_S.sum[part] := (WH_S.sum[part] ? WH_S.sum[part] : 0) + add
    file := RegExReplace(SetFile, "[^\\]+$") "stats.ini"
    IniRead, old, %file%, %section%, %key%, 0
    IniWrite, % (old + 0 = "" ? 0 : old) + add, %file%, %section%, %key%
}

; Once a minute while a training runs. A pause does not count, the timer stands still then
WH_Tick() {
    global WH_S
    now := A_TickCount
    if (A_IsPaused or !WH_S.hello or WH_S.ended or now - WH_S.tick < 60000)
        return
    if (!WH_S.waiting)
        WH_Count("Time", WH_S.sleeping ? "Sleeping" : WH_S.name, Round(Min(now - WH_S.tick, 70000) / 1000))
    WH_S.tick := now
    WH_Day()
}

WH_Day() {
    file := RegExReplace(SetFile, "[^\\]+$") "stats.ini", age := A_NowUTC
    IniRead, begin, %file%, Day, Begin, %A_Space%
    if begin is not digit
        begin := ""

    if (begin != "") {
        EnvSub, age, %begin%, Seconds
        if (age < 86400)
            return

        IniRead, times, %file%, Time
        list := "", text := ""
        Loop, Parse, times, `n, `r
            if (RegExMatch(A_LoopField, "^(.+)=(\d+)$", m))
                list .= m2 "|" m1 "`n"
        Sort, list, N R

        Loop, Parse, list, `n
        {
            if (A_LoopField = "")
                continue

            part := StrSplit(A_LoopField, "|"), name := part[2]
            IniRead, done, %file%, Sessions, %name%, 0
            text .= (text = "" ? "" : "`n") "**" name ":** " WH_Time(part[1] * 1000) (done ? ", " done (done = 1 ? " session" : " sessions") : "")
        }

        if (text != "") {
            fields := []
            for _, key in ["Attacks", "Gripped", "Rejoined"] {
                IniRead, count, %file%, Count, %key%, 0
                fields.Push([key, count ""])
            }

            ; the macro was closed when the 24 hours were over: say which day it was
            WH_Event(age < 90000 ? "The last 24 hours" : "Your last training day", (age < 90000 ? "" : "Started <t:" WH_Unix(begin) ":f>`n") text, 0x2E9E44, false, "", fields)
        }
    }

    FileDelete, %file%
    IniWrite, %A_NowUTC%, %file%, Day, Begin
}

WH_Unix(utc) {
    EnvSub, utc, 19700101000000, Seconds
    return utc
}

; ------------------------------------------------------------
; Other messages
; ------------------------------------------------------------

; Forgotten in the pause: one message after 15 minutes, once for every pause. AHK timers stand still in a pause,
; so LogHover calls this, that one runs from a Windows timer
WH_PauseCheck() {
    global WH_S
    static since := 0, told := false, busy := false, next := 0, off := 0

    if (busy)
        return

    if (!A_IsPaused or !IsObject(WH_S) or !WH_S.hello or WH_S.ended) {
        if (++off > 5) ; a hotkey can look like the end of the pause for a moment
            since := 0, told := false
        return
    }

    off := 0, now := A_TickCount, busy := true
    if (!since)
        since := now
    if (!told and now - since >= 900000)
        told := true, WH_Event("Still paused", "The macro has been paused for 15 minutes. Press K to continue.", 0xE0A13A, true, "", WH_Fields(true))
    if (told and now >= next and (WH_S.line.Length() or IsObject(WH_S.req)))
        next := now + 250, WH_Pump()
    busy := false
}

; A new version came out during a training, called by src\shared\update. Once for every version
; macro = there is something to install, autoHave = the Auto he has when there is a new one
WH_NewVersion(names, macro := true, autoHave := "") {
    global UP
    if (!WH_On())
        return
    ini := UP.ini
    IniRead, told, %ini%, Updates, Told, %A_Space%
    if (told = names)
        return
    IniWrite, %names%, %ini%, Updates, Told
    WH_Event(names (InStr(names, " and ") ? " are" : " is") " out", macro ? "It never installs during a training. Close the macro when you have time, then open it again to update." : "Close the macro when you have time and start Auto again to get it.", 0x4A90D9, false, "", [["You have", (macro ? UP.version : "") (macro and autoHave != "" ? ", " : "") (autoHave != "" ? "Auto " autoHave : "")]])
}
