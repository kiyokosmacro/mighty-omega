; ============================================================
; macro/license/reader.ahk
; Auto reads the menus of the game with the English text reader of Windows. Installs it when this PC does not have it.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Looking
; ------------------------------------------------------------

; Does Windows have the English text reader? The ones of other languages read PLAY or Region wrong, then Auto gets stuck in the menu
RD_Has() {
    DllCall("LoadLibrary", "Str", "combase"), DllCall("combase\RoInitialize", "UInt", 0)
    engine := 0, lang := 0, text := 0
    readers := RD_Class("Windows.Media.Ocr.OcrEngine", "{5BFFA85A-3384-3540-9940-699120D428A8}")
    langs := RD_Class("Windows.Globalization.Language", "{9B0252AC-0C27-44F8-B792-9793FB66C63E}")

    if (readers and langs) {
        DllCall("combase\WindowsCreateString", "WStr", "en-US", "UInt", 5, "Ptr*", text)
        DllCall(NumGet(NumGet(langs + 0) + 6 * A_PtrSize), "Ptr", langs, "Ptr", text, "Ptr*", lang)
        DllCall("combase\WindowsDeleteString", "Ptr", text)
        if (lang)
            DllCall(NumGet(NumGet(readers + 0) + 9 * A_PtrSize), "Ptr", readers, "Ptr", lang, "Ptr*", engine), ObjRelease(lang)
        if (engine)
            ObjRelease(engine)
    }

    if (readers)
        ObjRelease(readers)
    if (langs)
        ObjRelease(langs)
    return engine ? true : false
}

RD_Class(name, iid) {
    text := 0, obj := 0, VarSetCapacity(id, 16)
    DllCall("combase\WindowsCreateString", "WStr", name, "UInt", StrLen(name), "Ptr*", text)
    DllCall("ole32\CLSIDFromString", "WStr", iid, "Ptr", &id)
    DllCall("combase\RoGetActivationFactory", "Ptr", text, "Ptr", &id, "Ptr*", obj)
    DllCall("combase\WindowsDeleteString", "Ptr", text)
    return obj
}

; ------------------------------------------------------------
; Installing
; ------------------------------------------------------------

; Asks and starts it. Gives true when it runs, then ReaderStep goes on. pretend = only shows how it looks, see src\macro\dev
RD_Install(pretend := false) {
    global ReaderPid, ReaderHandle, ReaderAt
    Process, Exist, dism.exe ; it still runs from before, the macro was closed in the meantime
    pid := pretend ? 0 : ErrorLevel

    if (!pid) {
        SetTimer, ReaderButtons, 20
        MsgBox, 262209, Kiyoko's Mighty Omega Macro - Text reader, Auto needs the English text reader from Windows to read the game.`n`nInstall it? It is free, from Microsoft, and can take up to 10 minutes. The language of your Windows stays the same.
        IfMsgBox, Cancel
        {
            Notify("Auto did not start, it needs the English text reader")
            return false
        }

        if (pretend)
            Run, %A_WinDir%\System32\ping.exe -n 41 127.0.0.1,, Hide UseErrorLevel, pid
        else
            Run, *RunAs %A_WinDir%\System32\dism.exe /Online /Add-Capability /CapabilityName:Language.OCR~~~en-US~0.0.1.0 /NoRestart /Quiet,, Hide UseErrorLevel, pid

        if (ErrorLevel or !pid) {
            RD_Say("The text reader was not installed, so Auto did not start.`n`nPress Done to try again, and click Yes when Windows asks.")
            return false
        }
    }

    ReaderPid := pid, ReaderAt := A_TickCount
    ReaderHandle := DllCall("OpenProcess", "UInt", 0x101000, "Int", 0, "UInt", pid, "Ptr") ; only to wait for it and to see how it ended
    Notify("Installing the English text reader")
    SetTimer, ReaderStep, 500
    return true
}

; Every way of closing asks this first, true = stay open. The install belongs to Windows and is not stopped in the middle.
; J counts in every program, so while it installs it only works in the macro or in Roblox: they write something else in the meantime
RD_Stay(key := false) {
    global ReaderPid
    static asking := false
    if (!ReaderPid)
        return false

    WinGet, front, PID, A
    if (asking or (key and front != DllCall("GetCurrentProcessId") and !HUD_Front()))
        return true

    asking := true
    MsgBox, 262452, Kiyoko's Mighty Omega Macro, The text reader is still installing. Close the macro?`n`nWindows finishes the install by itself. Open the macro again later and press Done in the Auto tab.
    asking := false
    IfMsgBox, Yes
        return false
    return true
}

RD_Say(text) {
    Notify(StrSplit(text, "`n")[1])
    MsgBox, 262192, Kiyoko's Mighty Omega Macro, %text%
}

; The names of the buttons in the box
ReaderButtons:
    If (!WinExist("Kiyoko's Mighty Omega Macro - Text reader ahk_class #32770"))
        Return
    SetTimer, ReaderButtons, Off
    ControlSetText, Button1, Install, Kiyoko's Mighty Omega Macro - Text reader ahk_class #32770
Return

; The time next to the bar, and what happens when it is done
ReaderStep:
    ReaderMin := (A_TickCount - ReaderAt) // 60000
    ReaderText := "Installing the text reader... " (ReaderMin ? ReaderMin " min" : (A_TickCount - ReaderAt) // 1000 " s")
    If (ReaderText != ReaderLast)
        GuiControl,, au27, % ReaderLast := ReaderText
    Process, Exist, %ReaderPid%
    If (ErrorLevel)
        Return

    SetTimer, ReaderStep, Off
    ReaderEnd := 1
    If (ReaderHandle)
        DllCall("GetExitCodeProcess", "Ptr", ReaderHandle, "UInt*", ReaderEnd), DllCall("CloseHandle", "Ptr", ReaderHandle)
    ReaderPid := 0, ReaderHandle := 0, AutoBusy := false
    GuiControl,, au15, Done
    If (OpenTab = "AU")
        Gosub, AutoBoxes

    If (ReaderEnd = 0 or ReaderEnd = 3010 or RD_Has()) { ; 3010 = fine, Windows only wants a restart some time
        ReaderOk := true ; this program may not see the new one yet, Auto is a new program
        Notify("Text reader installed")
        Gosub, Auto
    } Else {
        RD_Say("Windows could not install the text reader, so Auto did not start.`n`nCheck your internet and press Done to try again. By hand: Windows Settings, Time and language, Language, Add a language, English (United States).")
    }
Return
