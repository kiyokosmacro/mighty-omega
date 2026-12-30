; ============================================================
; macro/license/auto.ahk
; Starts Auto. The Auto code is not in the free macro: only the server gives it, and only for a key that is allowed on this PC.
; LIC_StartAuto puts both together as a second script and starts that, straight from memory: the code is never in a file.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Starting it
; ------------------------------------------------------------

; Gives what went wrong. When it works this macro closes and the new one goes on. folder = other Auto files instead, only for the owner, see DEV_AutoFolder
LIC_StartAuto(key, folder := "") {
    global UP

    code := LIC_FetchCode(key, reason)
    if (code = "")
        return LIC_Text(reason)

    if (folder != "")
        code := Func("DEV_ReadFolder").Call(folder, LIC_Ticket(key))
    if (code = "")
        return "No Auto files in " folder

    source := LIC_Source()
    if (source = "")
        return "Could not read the macro. Install it again."

    source .= "`n" code, code := "", hwnd := 0
    EnvSet, KIYOKO_HOME, %A_ScriptDir%
    EnvSet, KIYOKO_APP, %A_ScriptFullPath%
    pid := LIC_Run(A_IsCompiled ? """" A_ScriptFullPath """ /script /CP65001 /ErrorStdOut *" : """" A_AhkPath """ /CP65001 /ErrorStdOut *", source), source := ""
    old := A_DetectHiddenWindows
    DetectHiddenWindows, On
    if (pid)
        Loop, 100  ; its window is there = it has read everything
        {
            Sleep, 100
            hwnd := WinExist("ahk_class AutoHotkey ahk_pid " pid)
            Process, Exist, %pid%
        } Until (hwnd or !ErrorLevel)
    DetectHiddenWindows, %old%

    if (!hwnd) {
        if (pid)
            Process, Close, %pid%
        EnvSet, KIYOKO_HOME
        return "Auto did not start. Update the macro and try again."
    }

    UP.quiet := true  ; an update that waits for closing is not for now
    ExitApp
}

; Starts a program that reads the text from its input (* = AutoHotkey takes the script from there). Gives its process id or 0
LIC_Run(command, text) {
    p := A_PtrSize, dir := A_ScriptDir, size := StrPut(text, "UTF-8") - 1
    VarSetCapacity(data, size + 1, 0), StrPut(text, &data, size + 1, "UTF-8")
    VarSetCapacity(sec, 3 * p, 0), NumPut(3 * p, sec, 0, "UInt"), NumPut(1, sec, 2 * p, "Int")
    if (!DllCall("CreatePipe", "Ptr*", hRead, "Ptr*", hWrite, "Ptr", &sec, "UInt", 0))
        return 0

    DllCall("SetHandleInformation", "Ptr", hWrite, "UInt", 1, "UInt", 0)  ; only the reading end is for the new one, or it never sees the end
    VarSetCapacity(si, 104, 0), NumPut(p = 8 ? 104 : 68, si, 0, "UInt"), NumPut(0x100, si, p = 8 ? 60 : 44, "UInt"), NumPut(hRead, si, p = 8 ? 80 : 56, "Ptr")
    VarSetCapacity(pi, 24, 0), pid := 0
    ok := DllCall("CreateProcessW", "Ptr", 0, "WStr", command, "Ptr", 0, "Ptr", 0, "Int", 1, "UInt", 0, "Ptr", 0, "WStr", dir, "Ptr", &si, "Ptr", &pi)
    DllCall("CloseHandle", "Ptr", hRead)

    if (ok) {
        ; waits until it was read, and fails right away when the new one is gone
        ok := DllCall("WriteFile", "Ptr", hWrite, "Ptr", &data, "UInt", size, "UInt*", done, "Ptr", 0) and done = size
        pid := ok ? NumGet(pi, 2 * p, "UInt") : 0
        DllCall("CloseHandle", "Ptr", NumGet(pi, 0, "Ptr")), DllCall("CloseHandle", "Ptr", NumGet(pi, p, "Ptr"))
    }

    DllCall("CloseHandle", "Ptr", hWrite), DllCall("RtlZeroMemory", "Ptr", &data, "Ptr", size)
    return pid
}

; The text of this macro with all its files. The exe has it inside
LIC_Source() {
    if (A_IsCompiled) {
        res := DllCall("FindResource", "Ptr", 0, "Str", ">AUTOHOTKEY SCRIPT<", "Ptr", 10, "Ptr")
        if (!res)
            res := DllCall("FindResource", "Ptr", 0, "Ptr", 1, "Ptr", 10, "Ptr")
        size := DllCall("SizeofResource", "Ptr", 0, "Ptr", res, "UInt")
        at := DllCall("LockResource", "Ptr", DllCall("LoadResource", "Ptr", 0, "Ptr", res, "Ptr"), "Ptr")
        return at and size ? LTrim(StrGet(at, size, "UTF-8"), Chr(0xFEFF)) : ""
    }

    FileRead, text, %A_ScriptFullPath%

    while (RegExMatch(text, "m)^#Include %A_ScriptDir%\\(src\\[\w\\-]+\.ahk)\s*$", m)) {
        FileRead, part, %A_ScriptDir%\%m1%
        if (part = "")
            return ""

        text := StrReplace(text, m, part "`n",, 1)
    }

    return text
}

; ------------------------------------------------------------
; Finding and closing it
; ------------------------------------------------------------

; The hidden main window of Auto gets this name, so it can be found again
LIC_Name() {
    return "Kiyoko's Macro Auto" (InStr(SetFile, "KiyokoMacroTest") ? " Test" : "")
}

LIC_NameAuto() {
    old := A_DetectHiddenWindows
    DetectHiddenWindows, On
    WinSetTitle, ahk_id %A_ScriptHwnd%,, % LIC_Name()
    DetectHiddenWindows, %old%
}

; Auto still runs from before: only one at a time
LIC_CloseAuto() {
    old := A_DetectHiddenWindows, oldMode := A_TitleMatchMode
    DetectHiddenWindows, On
    SetTitleMatchMode, 1
    title := LIC_Name() " ahk_class AutoHotkey"
    if (WinExist(title)) {
        WinClose, %title%
        WinWaitClose, %title%,, 3
    }
    SetTitleMatchMode, %oldMode%
    DetectHiddenWindows, %old%
}

; From Auto back to the normal macro
LIC_BackToApp() {
    EnvGet, app, KIYOKO_APP
    EnvSet, KIYOKO_HOME
    Run, % SubStr(app, -3) = ".ahk" ? """" A_AhkPath """ """ app """" : """" app """",, UseErrorLevel
    ExitApp
}
