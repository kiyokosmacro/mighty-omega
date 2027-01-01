; ============================================================
; macro/license/server.ahk
; Asks the server if the key is good, and gets the Auto code.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

global LIC_URL := "https://kiyoko.fr0st.xyz"
global LIC_PUB := "4543533120000000DED7836852690015883CBCCBF91762059654E4C640A02DC736AD499067F86C97DE8BBB10A3F99074A96BA62371E17BB146BB65B426510291FF8472EFFD86FE27"

; ------------------------------------------------------------
; The key
; ------------------------------------------------------------

LIC_CleanKey(key) {
    StringUpper, key, key
    return RegExReplace(key, "[^A-Z0-9-]")
}

LIC_KeyLooksRight(key) {
    return RegExMatch(key, "^KYO(-[A-Z0-9]{4}){3}$") ? true : false
}

; A number for this PC. Hashed, so the real numbers never leave it
LIC_HWID() {
    RegRead, guid, HKLM\SOFTWARE\Microsoft\Cryptography, MachineGuid
    DriveGet, serial, Serial, % SubStr(A_WinDir, 1, 3)
    return LIC_Sha256Hex(guid "|" serial)
}

; ------------------------------------------------------------
; Asking
; ------------------------------------------------------------

; Sends the question and does not wait. more = other things to send, {name: text}. nonce = a new random number, so an old answer can not be used again
LIC_Ask(path, key, more := "") {
    global Version
    ask := {key: key, hwid: LIC_HWID(), nonce: LIC_Nonce(), at: A_TickCount, resp: "", req: ""}

    extra := ""
    for name, text in more
        extra .= ",""" name """:""" RegExReplace(text, "[^\w .,()+'-]") """"

    try {
        req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        req.Open("POST", LIC_URL path, true)
        req.SetRequestHeader("Content-Type", "application/json")
        req.SetTimeouts(5000, 10000, 15000, 20000)
        req.Send("{""key"":""" key """,""hwid"":""" ask.hwid """,""nonce"":""" ask.nonce """,""app"":""" Version """" extra "}")
        ask.req := req
    }

    return ask
}

; Is the answer there? Waits so many seconds
LIC_Answer(ask, seconds) {
    try {
        if (!ask.req.WaitForResponse(seconds) or ask.req.Status != 200)
            return false
        ask.resp := ask.req.ResponseText
        return ask.resp != ""
    }
    return false
}

LIC_Field(text, name) {
    RegExMatch(text, """" name """\s*:\s*""?([^"",}]*)", m)
    return m1
}

LIC_Nonce() {
    VarSetCapacity(b, 16, 0), s := ""
    DllCall("advapi32\SystemFunction036", "Ptr", &b, "UInt", 16) ; RtlGenRandom
    Loop, 16
        s .= Format("{:02x}", NumGet(b, A_Index - 1, "UChar"))
    return s
}

; Is it a yes from our server? Else reason says why
LIC_Check(ask, ByRef reason := "") {
    if (LIC_Field(ask.resp, "ok") != "true") {
        reason := LIC_Field(ask.resp, "reason")
        return false
    }
    ok := LIC_VerifySig("v1|ok|" ask.key "|" ask.hwid "|" LIC_Field(ask.resp, "expiry") "|" ask.nonce, LIC_PUB, LIC_Field(ask.resp, "sig"))
    reason := ok ? "" : "bad signature"
    return ok
}

; The server said no, and it is not a problem with the internet
LIC_IsNo(reason) {
    return reason = "not found" or reason = "revoked" or reason = "in use on another PC" or reason = "other game"
}

LIC_Text(reason) {
    if (InStr(reason, "macro too old") = 1)
        return "The new Auto needs Kiyoko's Mighty Omega Macro" SubStr(reason, 14) " or newer. Update the macro first: Settings, Updates."
    texts := {"not found": "This key does not exist. Copy it again, without anything missing.", "revoked": "This key was turned off. Ask on our Discord if you think that is wrong.", "in use on another PC": "This key is used on another PC. New PC or new Windows? Ask on our Discord.", "other game": "This key is for the macro of another game.", "no answer": "The server does not answer. Check your internet and try again in a few minutes.", "bad signature": "The answer did not come from our server. Update the macro and try again."}
    return texts[reason] != "" ? texts[reason] : "Could not check the key (" reason "). Try again in a few minutes."
}

; ------------------------------------------------------------
; What it is for
; ------------------------------------------------------------

LIC_Verify(key, ByRef reason := "") {
    ask := LIC_Ask("/verify", key)
    if (!LIC_Answer(ask, 20)) {
        reason := "no answer"
        return false
    }
    return LIC_Check(ask, reason)
}

; The Auto code as text, "" = no. It is signed too, so nobody in between can put other code in it
LIC_FetchCode(key, ByRef reason := "") {
    ask := LIC_Ask("/code", key, {ticket: LIC_Ticket(key)})
    if (!LIC_Answer(ask, 25)) {
        reason := "no answer"
        return ""
    }

    if (LIC_Field(ask.resp, "ok") != "true") {
        reason := LIC_Field(ask.resp, "reason"), needs := LIC_Field(ask.resp, "needs")
        if (reason = "macro too old" and RegExMatch(needs, "^[\d.]+$"))
            reason .= " " needs
        return ""
    }

    code := LIC_Payload(ask, "code", reason)
    if (RegExMatch(code, "AU_Ticket\(\) \{\s+return ""(\w+)""", m))
        LIC_SaveTicket(key, m1)
    return code
}

; What the server sent, checked and readable. what = "code" or "next", so one answer can not be used for the other
LIC_Payload(ask, what, ByRef reason := "") {
    payload := LIC_Field(ask.resp, "payload"), seed := ask.key "|" ask.hwid "|" ask.nonce
    if (!LIC_VerifySig("v1|" what "|" seed "|" LIC_Sha256Hex(payload), LIC_PUB, LIC_Field(ask.resp, "sig"))) {
        reason := "bad signature"
        return ""
    }

    size := LIC_Base64Decode(payload, raw), LIC_Deobfuscate(raw, size, seed, out)
    return size ? StrGet(&out, size, "UTF-8") : ""
}

; ------------------------------------------------------------
; The ticket
; ------------------------------------------------------------

; Every start of Auto gets a new ticket, and the next start only works with that one. So a key that is given away does not work,
; also not with a faked number of the PC. It is not in settings.ini, deleting that must not lock anybody out
LIC_Ticket(key) {
    RegRead, text, HKCU\Software\KiyokoMacro, % SubStr(LIC_Sha256Hex(key), 1, 16)
    return ErrorLevel or SubStr(text, 1, 4) != "enc:" ? "" : SEC_Open(text)
}

LIC_SaveTicket(key, ticket) {
    RegWrite, REG_SZ, HKCU\Software\KiyokoMacro, % SubStr(LIC_Sha256Hex(key), 1, 16), % SEC_Lock(ticket)
    RS_Flush() ; the PC can lose its power any time, and an older ticket looks like a copied key
}
