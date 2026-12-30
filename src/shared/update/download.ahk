; ============================================================
; shared/update/download.ahk
; Looks for a new version and downloads it in the background.
; Everything comes from the newest published release: VERSION.json says what is new, next to it are the setup and its signature (.sig).
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Asking
; ------------------------------------------------------------

; Looking and downloading, in the background
UP_Check(manual) {
    global UP
    UP.manual := manual, UP_State("checking")
    UP_Get("VERSION.json", "UP_GotVersion")
}

; as = the name it gets on this PC
UP_Get(name, next, as := "") {
    global UP
    UP.file := UP.dir "\" (as = "" ? name : as), UP.next := next, UP.until := A_TickCount + 120000
    FileDelete, % UP.file
    If (UP.from != "") {
        UP.req := "test", UP.copy := UP.from "\" name, UP.ready := A_TickCount + 900 ; about as long as the real one
    } Else {
        url := name = "auto-version" ? LIC_URL "/auto-version" : "https://github.com/kiyokosmacro/mighty-omega/releases/latest/download/" name
        Try {
            UP.req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
            UP.req.Open("GET", url, true), UP.req.SetTimeouts(10000, 10000, 10000, 60000), UP.req.Send()
        } Catch {
            UP_Lost()
            Return
        }
    }

    SetTimer, UP_Poll, 100
}

UP_Poll() {
    global UP

    ok := false

    If (UP.from != "") {
        If (A_TickCount < UP.ready)
            Return

        FileCopy, % UP.copy, % UP.file, 1
        ok := !ErrorLevel
    } Else {
        Try {
            If (!UP.req.WaitForResponse(0)) {
                If (A_TickCount < UP.until)
                    Return
            } Else If (UP.req.Status = 200) {
                s := ComObjCreate("ADODB.Stream"), s.Type := 1, s.Open(), s.Write(UP.req.ResponseBody), s.SaveToFile(UP.file, 2), s.Close()
                ok := true
            }
        } Catch {
            ok := false
        }
    }

    SetTimer, UP_Poll, Off
    UP.req := ""
    If (ok)
        Func(UP.next).Call()
    Else
        UP_Lost()
}

UP_Lost() {
    global UP
    UP.req := ""
    If (UP.next = "UP_GotAuto") ; only the version of Auto is missing, the rest goes on
        UP_GotAll("")
    Else
        UP_Fail()
}

UP_Fail() {
    global UP
    UP.req := ""
    FileDelete, % UP.setup
    UP_State(UP.manual ? "error" : "idle")
}

; ------------------------------------------------------------
; What is new
; ------------------------------------------------------------

UP_GotVersion() {
    global UP, AutoMode

    FileRead, text, % UP.file
    If (!RegExMatch(text, """macro""\s*:\s*""(\d+\.\d+\.\d+)""", m) ) {
        UP_Fail()
        Return
    }

    UP.newMacro := m1, list := "", UP.any := false

    For _, a in UP_Apps() {
        RegExMatch(text, """" a.id """\s*:\s*""(\d+\.\d+\.\d+)""", live)
        have := UP.app = a.id ? UP.version : ""
        If (have = "" and A_IsCompiled and FileExist(A_ScriptDir "\" a.name ".exe"))
            FileGetVersion, have, % A_ScriptDir "\" a.name ".exe"
        If (have != "" and live1 != "" and UP_Newer(live1, have)) {
            UP.any := true
            If (UP.app = a.id) ; every app only talks about itself, the macro about Auto too
                list := a.name " " live1
        }
    }

    UP.list := list
    If (UP_UsesAuto() and (list != "" or !UP.tell or UP.manual or AutoMode))
        UP_Get("auto-version", "UP_GotAuto")
    Else
        UP_GotAll("")
}

; Was Auto started here before? Else nothing is ever said about it
UP_UsesAuto() {
    global UP, SavedKey
    If (UP.app != "macro" or SavedKey = "")
        Return false
    IniRead, have, %SetFile%, Auto, Version, %A_Space%
    UP.autoHave := RegExMatch(have, "^\d+\.\d+\.\d+$") ? have : ""
    Return UP.autoHave != ""
}

; The server says which Auto everyone gets, without the key: that would tie the key to this PC
UP_GotAuto() {
    global UP
    FileRead, live, % UP.file
    live := Trim(live, " `t`r`n")
    fresh := RegExMatch(live, "^\d+\.\d+\.\d+$") and UP_Newer(live, UP.autoHave)
    IniRead, seen, % UP.ini, Updates, AutoSeen, %A_Space%
    If (fresh and live = seen and (!UP.tell or UP.manual)) ; he pressed Restart for this one, it comes when he starts Auto
        fresh := false
    UP.autoNew := fresh ? live : ""
    UP_GotAll(fresh ? "Auto " live : "")
}

; auto = the new Auto or "". Alone it gets the same bar, Restart only opens the macro again then: the server gives it at the next start of Auto
UP_GotAll(auto) {
    global UP

    UP.next := "", list := UP.list, all := StrSplit(list (list != "" and auto != "" ? "|" : "") auto, "|"), UP.names := ""
    For i, name in all
        UP.names .= (i = 1 ? "" : i = all.Length() ? " and " : ", ") name
    If (UP.tell and !UP.manual and UP.names != "")
        Func("WH_NewVersion").Call(UP.names, list != "", auto != "" ? UP.autoHave : "")
    If (list = "" and !UP.any)
        FileDelete, % UP.setup ; what was installed last time. Not when another app still waits for it
    If (list = "" and auto != "" and (!UP.tell or UP.manual)) {
        UP_Ready()
    } Else If (list = "") {
        UP_State("latest")
    } Else If (UP.tell and !UP.manual) {
        UP_State("idle")
    } Else If (!A_IsCompiled) ; started as .ahk: there is nothing to install over
        UP_State("page")
    Else
        UP_State("updating"), UP_Get(UP_Setup() ".sig", "UP_GotSig", "Kiyokos-Macro-Setup.exe.sig")
}

; 5.10.0 is newer than 5.9.0
UP_Newer(a, b) {
    a := StrSplit(a, "."), b := StrSplit(b, ".")
    Loop, 3
        If (a[A_Index] + 0 != b[A_Index] + 0)
            Return a[A_Index] + 0 > b[A_Index] + 0
    Return false
}

; ------------------------------------------------------------
; The setup
; ------------------------------------------------------------

; The name of the setup in the release, like Kiyokos-Mighty-Omega_5.0.0_x64-setup.exe. installer\build.ps1 makes the same one
UP_Setup() {
    global UP
    Return "Kiyokos-Mighty-Omega_" UP.newMacro "_x64-setup.exe"
}

UP_GotSig() {
    global UP
    If (FileExist(UP.setup) and UP_Real()) ; downloaded before, still good
        UP_Ready()
    Else
        UP_Get(UP_Setup(), "UP_GotSetup", "Kiyokos-Macro-Setup.exe")
}

UP_GotSetup() {
    If (UP_Real())
        UP_Ready()
    Else
        UP_Fail()
}

UP_Ready() {
    global UP
    UP_State("ready")
    UP_Bar(UP.names (InStr(UP.names, " and ") ? " are" : " is") " ready. Restart to update now?")
}
