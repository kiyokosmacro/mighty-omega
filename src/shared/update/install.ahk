; ============================================================
; shared/update/install.ahk
; Checks the signature and installs. Only a setup with the right signature is ever started.
; The secret key for it is only on the PC of the owner.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Is it real?
; ------------------------------------------------------------

; Installing
; The setup is from the owner and it is the version from VERSION.json
UP_Real() {
    global UP
    FileGetVersion, v, % UP.setup
    v := StrSplit(v, "."), v := v[1] "." v[2] "." v[3]
    Return v = UP.newMacro and UP_Signed(UP.setup, UP.setup ".sig")
}

UP_Signed(file, sigFile) {
    static key := "45435331200000001ED43AE5629DB5DBEF2D61D707F6032462DA67C30ABBD3F7E2A91B4287CD6C24FC3644C8D33F2B38ACC3F30861FB4F3ADB91EEC4006D1DAE59188A5F2ED75CF0"

    FileRead, sig, %sigFile%
    sig := RegExReplace(sig, "[^0-9A-Fa-f]")
    If (StrLen(sig) != 128 or StrLen(key) != 144)
        Return false

    f := FileOpen(file, "r")
    If (!IsObject(f))
        Return false

    size := f.Length, VarSetCapacity(data, size), f.Pos := 0, read := f.RawRead(data, size), f.Close()
    If (!size or read != size)
        Return false

    UP_Hex(sig, sigBin), UP_Hex(key, keyBin), VarSetCapacity(hash, 32, 0), good := false
    DllCall("LoadLibrary", "Str", "bcrypt")

    If (DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", sha, "WStr", "SHA256", "Ptr", 0, "UInt", 0) = 0) {
        If (DllCall("bcrypt\BCryptHash", "Ptr", sha, "Ptr", 0, "UInt", 0, "Ptr", &data, "UInt", size, "Ptr", &hash, "UInt", 32) = 0)
            If (DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", ec, "WStr", "ECDSA_P256", "Ptr", 0, "UInt", 0) = 0) {
                If (DllCall("bcrypt\BCryptImportKeyPair", "Ptr", ec, "Ptr", 0, "WStr", "ECCPUBLICBLOB", "Ptr*", pub, "Ptr", &keyBin, "UInt", 72, "UInt", 0) = 0) {
                    good := DllCall("bcrypt\BCryptVerifySignature", "Ptr", pub, "Ptr", 0, "Ptr", &hash, "UInt", 32, "Ptr", &sigBin, "UInt", 64, "UInt", 0) = 0
                    DllCall("bcrypt\BCryptDestroyKey", "Ptr", pub)
                }

                DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", ec, "UInt", 0)
            }
        DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", sha, "UInt", 0)
    }

    Return good
}

UP_Hex(hex, ByRef bin) {
    VarSetCapacity(bin, StrLen(hex) // 2, 0)
    Loop, % StrLen(hex) // 2
        NumPut("0x" SubStr(hex, A_Index * 2 - 1, 2), bin, A_Index - 1, "UChar")
}

; ------------------------------------------------------------
; Installing
; ------------------------------------------------------------

; Restart: closes all apps, installs and opens the same ones again. m = macro, p = PvP, t = PvP only next to the clock, c = AutoCook
UP_Install() {
    global UP

    If (UP_Training()) {
        UP.manual := true, UP_State("training")
        Return
    }

    If (UP.list = "") { ; only Auto
        UP_SeenAuto(), UP_Look("Restarting...")
        Reload
        Return
    }

    If (!UP_Real()) {
        UP.manual := true, UP_Bar(""), UP_Fail()
        Return
    }

    pvp := A_ScriptDir "\Kiyoko's PvP.exe", old := A_DetectHiddenWindows
    DetectHiddenWindows, Off
    seen := WinExist("Kiyoko's PvP ahk_class AutoHotkeyGUI ahk_exe " pvp)
    DetectHiddenWindows, %old%
    others := UP_Others(), open := ""
    For _, a in UP_Apps() {
        there := a.id = UP.app
        For _, b in others
            there := there or b.id = a.id
        If (there)
            open .= a.id = "pvp" and !seen ? "t" : a.key
    }

    If (others.Length()) {
        DllCall("PostMessage", "Ptr", 0xFFFF, "UInt", UP.closeMsg, "Ptr", DllCall("GetCurrentProcessId"), "Ptr", 0)
    }

    UP_SeenAuto(), UP.installing := true, UP.manual := true, UP_Look("Restarting...")
    Run, % """" UP.setup """ /S /OPEN=" open, % UP.dir
    ExitApp
}

; Else the bar would come back for Auto after the restart
UP_SeenAuto() {
    global UP
    If (UP.autoNew != "")
        IniWrite, % UP.autoNew, % UP.ini, Updates, AutoSeen
}

; ------------------------------------------------------------
; Several apps open
; ------------------------------------------------------------

; All apps of the setup, key = what the setup calls it in /OPEN
UP_Apps() {
    Return [{id: "macro", name: "Kiyoko's Mighty Omega Macro", key: "m"}, {id: "cook", name: "Kiyoko's AutoCook", key: "c"}, {id: "pvp", name: "Kiyoko's PvP", key: "p"}]
}

; The other ones that are open
UP_Others() {
    global UP
    list := []
    For _, a in UP_Apps()
        If (a.id != UP.app and UP_Open(A_ScriptDir "\" a.name ".exe"))
            list.Push(a)
    Return list
}

UP_Open(file) {
    old := A_DetectHiddenWindows
    DetectHiddenWindows, On
    open := WinExist("ahk_exe " file)
    DetectHiddenWindows, %old%
    Return open
}

; The other app installs an update, or (what = 1) it was closed with "Later" and this one installs it when it is closed
UP_CloseNow(pid, what) {
    global UP
    If (pid = DllCall("GetCurrentProcessId"))
        Return
    If (what = 1) {
        UP.wait := true
        Return
    }
    UP.quiet := true
    SetTimer, UP_Bye, -10
}

UP_Bye() {
    ExitApp
}

; "Later": it installs when the app is closed. Not when the other one is still open, then that one does it
UP_OnExit(reason) {
    global UP
    If ((UP.state != "ready" and !UP.wait) or UP.installing or UP.quiet or !UP.auto or (reason != "Exit" and reason != "Menu" and reason != "Close"))
        Return
    If (UP_Others().Length()) {
        DllCall("PostMessage", "Ptr", 0xFFFF, "UInt", UP.closeMsg, "Ptr", DllCall("GetCurrentProcessId"), "Ptr", 1)
        Return
    }
    If ((UP.app = "pvp" and UP_Training()) or !UP_Real())
        Return
    UP_SeenAuto()
    Run, % """" UP.setup """ /S", % UP.dir
}
