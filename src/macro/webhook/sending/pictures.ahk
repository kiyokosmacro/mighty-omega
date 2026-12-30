; ============================================================
; macro/webhook/sending/pictures.ahk
; Pictures of the Roblox window itself, no PrintScreen (Flameshot and Lightshot take that key) and never the Roblox folder.
; They are in an own folder, deleted when Discord has them. What could not be sent stays 7 days, 50 pictures at most.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Taking one
; ------------------------------------------------------------

; A picture of only the Roblox window, also when something is in front of it. Gives the path or ""
WH_Shot() {
    return WH_File(WH_Look())
}

; The picture in the memory, fast. WH_File makes the file of it later, that is the slow part
WH_Look() {
    hwnd := HUD_Window()
    if (!hwnd)
        return ""

    c := HUD_Client(hwnd)
    if (c.w < 200 or c.h < 150)  ; minimized
        return ""

    s := HUD_NewSurface(c.w, c.h)
    if (!s)
        return ""

    Loop, 3  ; the very first one can be black
    {
        DllCall("PrintWindow", "Ptr", hwnd, "Ptr", s.dc, "UInt", 3), DllCall("GdiFlush")
        if (!(black := WH_Black(s)))
            break

        Sleep, 60
    }

    if (black) {  ; some graphics drivers give nothing: take it from the screen, but only when Roblox is in front
        HUD_Free(s), s := HUD_Front() ? HUD_Grab() : ""
        if (!s)
            return ""
    }

    return s
}

WH_File(s) {
    static count := 0

    if (!IsObject(s))
        return ""

    name := WH_Folder() "\km_" A_Now "_" A_MSec "_" ++count, file := "", ok := false

    for _, v in [["png", 9999, 0], ["jpg", 2560, 92], ["jpg", 1600, 80]] {  ; png = sharp, about 1 MB. Smaller only when it is too much for Discord
        WH_Remove(file), file := name "." v[1]
        ok := WH_Save(s, file, v[2], v[3])
        FileGetSize, size, %file%
        if (!ok or size <= 7000000)
            break
    }

    HUD_Free(s)
    return ok and FileExist(file) ? file : ""
}

WH_Black(s) {
    Loop, 400
    {
        x := Mod(A_Index * 7919, s.w), y := Mod(A_Index * 104729, s.h)
        if (NumGet(s.p + 0, (y * s.w + x) * 4, "UInt") & 0xFFFFFF)
            return false
    }
    return true
}

; quality 0 = png
WH_Save(s, file, wide, quality) {
    static token := 0

    if (!token) {
        DllCall("LoadLibrary", "Str", "gdiplus")
        VarSetCapacity(si, 24, 0), NumPut(1, si, 0, "UInt")
        DllCall("gdiplus\GdiplusStartup", "Ptr*", token, "Ptr", &si, "Ptr", 0)
    }

    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", s.w, "Int", s.h, "Int", s.w * 4, "Int", 0x22009, "Ptr", s.p, "Ptr*", bmp)
    if (!bmp)
        return false

    if (s.w > wide) {
        w := wide, h := Round(s.h * wide / s.w)
        DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", 0, "Int", 0x22009, "Ptr", 0, "Ptr*", small)
        DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", small, "Ptr*", g)
        DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", 7)
        DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", bmp, "Int", 0, "Int", 0, "Int", w, "Int", h)
        DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g), DllCall("gdiplus\GdipDisposeImage", "Ptr", bmp), bmp := small
    }

    VarSetCapacity(jpg, 16, 0), DllCall("ole32\CLSIDFromString", "WStr", "{557CF40" (quality ? 1 : 6) "-1A04-11D3-9A73-0000F81EF32E}", "Ptr", &jpg)
    VarSetCapacity(par, 48, 0), VarSetCapacity(q, 4, 0), NumPut(quality, q, 0, "UInt"), NumPut(1, par, 0, "UInt")
    DllCall("ole32\CLSIDFromString", "WStr", "{1D5BE4B5-FA4A-452D-9CDD-5DB35105E7EB}", "Ptr", &par + A_PtrSize)
    NumPut(1, par, A_PtrSize + 16, "UInt"), NumPut(4, par, A_PtrSize + 20, "UInt"), NumPut(&q, par, A_PtrSize + 24, "Ptr")
    r := DllCall("gdiplus\GdipSaveImageToFile", "Ptr", bmp, "WStr", file, "Ptr", &jpg, "Ptr", quality ? &par : 0)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", bmp)
    return r = 0
}

; A picture for a message that comes later, only when it is going to be used
WH_Keep() {
    return WH_On() ? WH_Shot() : ""
}

; ------------------------------------------------------------
; Folders
; ------------------------------------------------------------

; Pictures
WH_Folder() {
    EnvGet, base, LOCALAPPDATA
    folder := base "\KiyokoMacro\Pictures"
    if (!FileExist(folder))
        FileCreateDir, %folder%
    return folder
}

; Folders of the user: 0x0E = Videos, 0x27 = Pictures, also when they were moved (OneDrive)
WH_UserFolder(id) {
    VarSetCapacity(path, 1040, 0)
    DllCall("shell32\SHGetFolderPathW", "Ptr", 0, "Int", id, "Ptr", 0, "UInt", 0, "Ptr", &path)
    return StrGet(&path, "UTF-16")
}

; The pictures from Clip Username stay here for the user, the last 10 attacks (WH_ProofTidy)
WH_ProofFolder() {
    folder := WH_UserFolder(0x27) "\Kiyoko's Macro"
    if (!FileExist(folder))
        FileCreateDir, %folder%
    return folder
}

WH_Proof(files) {
    FormatTime, day,, yyyy-MM-dd HH.mm.ss
    saved := 0
    for i, one in files {
        to := WH_ProofFolder() "\" day " (" i ")." WH_Ext(one)
        FileCopy, %one%, %to%
        saved += FileExist(to) != ""  ; ErrorLevel says it worked when the picture is missing
    }
    if (saved)
        WH_ProofTidy(day)
    return saved
}

; Only the pictures of the last 10 attacks stay, they are about 20 MB each. One attack = the same date and time in the name, newest = the
; one that was just saved. Every file with another name belongs to the user and is never touched
WH_ProofTidy(newest, keep := 10) {
    static mine := "^(\d{4}-\d\d-\d\d \d\d\.\d\d\.\d\d) \(\d+\)\.(png|jpg)$"
    days := {}, list := ""

    Loop, Files, % WH_ProofFolder() "\*.*"
        if (RegExMatch(A_LoopFileName, mine, m) and m1 != newest and !days.HasKey(m1))
            days[m1] := true, list .= m1 "`n"

    Sort, list, R  ; the names sort like the time
    Loop, Parse, list, `n
    {
        if (A_Index < keep or A_LoopField = "")
            continue
        Loop, Files, % WH_ProofFolder() "\" A_LoopField " (*).*"
            if (RegExMatch(A_LoopFileName, mine))
                FileDelete, %A_LoopFileFullPath%
    }
}

; ------------------------------------------------------------
; Files
; ------------------------------------------------------------

; Only ever deletes own pictures from the own folder
WH_Ext(file) {
    return SubStr(file, -2) = "png" ? "png" : "jpg"
}

WH_Remove(file) {
    if (file != "" and InStr(file, WH_Folder() "\km_") = 1)
        FileDelete, %file%
}

WH_Tidy() {
    list := ""

    Loop, Files, % WH_Folder() "\km_*.*"
    {
        age := A_Now
        EnvSub, age, %A_LoopFileTimeModified%, Days
        if (age >= 7)
            WH_Remove(A_LoopFileFullPath)
        else
            list .= A_LoopFileTimeModified A_LoopFileName "`n"
    }

    Sort, list, R
    Loop, Parse, list, `n
        if (A_Index > 50 and A_LoopField != "")
            WH_Remove(WH_Folder() "\" SubStr(A_LoopField, 15))
}
