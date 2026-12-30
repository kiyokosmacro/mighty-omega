; ============================================================
; macro/license/secrets.ahk
; Keeps the key and the webhook encrypted in settings.ini.
; Encrypted by Windows (DPAPI): only the same Windows user on the same PC can read them, so the file can be shown or sent.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

SEC_Save(section, name, text) {
    if (text = "")
        IniDelete, %SetFile%, %section%, %name%
    else {
        safe := SEC_Lock(text)
        IniWrite, % safe = "" ? text : safe, %SetFile%, %section%, %name%
    }
}

; "" = nothing there, or it is from another PC. An older one that is still readable gets encrypted
SEC_Read(section, name) {
    IniRead, text, %SetFile%, %section%, %name%, %A_Space%
    text := Trim(text)
    if (text = "" or text = "ERROR")
        return ""
    if (SubStr(text, 1, 4) == "enc:")
        return SEC_Open(text)
    SEC_Save(section, name, text)
    return text
}

SEC_Lock(text) {
    size := StrPut(text, "UTF-8") - 1, VarSetCapacity(data, size + 1, 0), StrPut(text, &data, size + 1, "UTF-8")
    n := SEC_Crypt("CryptProtectData", data, size, out)
    if (!n)
        return ""
    hex := "enc:"
    Loop, %n%
        hex .= Format("{:02X}", NumGet(out, A_Index - 1, "UChar"))
    return hex
}

SEC_Open(text) {
    static last := "", plain := ""  ; the webhook is asked for all the time
    if (last == text)
        return plain
    n := SEC_Crypt("CryptUnprotectData", data, LIC_Hex2Bin(SubStr(text, 5), data), out)
    last := text, plain := n ? StrGet(&out, n, "UTF-8") : ""
    return plain
}

SEC_Crypt(what, ByRef data, size, ByRef out) {
    p := A_PtrSize, VarSetCapacity(from, 2 * p, 0), VarSetCapacity(to, 2 * p, 0)
    NumPut(size, from, 0, "UInt"), NumPut(&data, from, p, "Ptr")
    if (!DllCall("Crypt32\" what, "Ptr", &from, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Ptr", 0, "UInt", 1, "Ptr", &to))
        return 0
    n := NumGet(to, 0, "UInt"), at := NumGet(to, p, "Ptr")
    VarSetCapacity(out, n, 0), DllCall("RtlMoveMemory", "Ptr", &out, "Ptr", at, "Ptr", n), DllCall("LocalFree", "Ptr", at)
    return n
}
