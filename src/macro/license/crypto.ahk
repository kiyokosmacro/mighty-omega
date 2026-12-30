; ============================================================
; macro/license/crypto.ahk
; Signatures, hashes and base64, with what Windows has (bcrypt and crypt32).
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; verify an ECDSA P-256 signature over SHA256(msg) - same calls as src\shared\update\install.ahk
LIC_VerifySig(msg, pubHex, sigHex) {
    sz := StrPut(msg, "UTF-8")
    VarSetCapacity(data, sz, 0)
    StrPut(msg, &data, sz, "UTF-8")
    sz := sz - 1
    LIC_Hex2Bin(sigHex, sigBin), LIC_Hex2Bin(pubHex, keyBin)
    VarSetCapacity(hash, 32, 0), good := false
    DllCall("LoadLibrary", "Str", "bcrypt")

    if (DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", sha, "WStr", "SHA256", "Ptr", 0, "UInt", 0) = 0) {
        if (DllCall("bcrypt\BCryptHash", "Ptr", sha, "Ptr", 0, "UInt", 0, "Ptr", &data, "UInt", sz, "Ptr", &hash, "UInt", 32) = 0)
            if (DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", ec, "WStr", "ECDSA_P256", "Ptr", 0, "UInt", 0) = 0) {
                if (DllCall("bcrypt\BCryptImportKeyPair", "Ptr", ec, "Ptr", 0, "WStr", "ECCPUBLICBLOB", "Ptr*", pub, "Ptr", &keyBin, "UInt", 72, "UInt", 0) = 0) {
                    good := DllCall("bcrypt\BCryptVerifySignature", "Ptr", pub, "Ptr", 0, "Ptr", &hash, "UInt", 32, "Ptr", &sigBin, "UInt", 64, "UInt", 0) = 0
                    DllCall("bcrypt\BCryptDestroyKey", "Ptr", pub)
                }

                DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", ec, "UInt", 0)
            }
        DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", sha, "UInt", 0)
    }

    return good
}

LIC_Sha256Hex(str) {
    sz := StrPut(str, "UTF-8") - 1
    VarSetCapacity(data, sz + 1, 0), StrPut(str, &data, sz + 1, "UTF-8")
    VarSetCapacity(hash, 32, 0)
    DllCall("LoadLibrary", "Str", "bcrypt")
    if (DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", sha, "WStr", "SHA256", "Ptr", 0, "UInt", 0) = 0) {
        DllCall("bcrypt\BCryptHash", "Ptr", sha, "Ptr", 0, "UInt", 0, "Ptr", &data, "UInt", sz, "Ptr", &hash, "UInt", 32)
        DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", sha, "UInt", 0)
    }

    out := ""
    Loop, 32
        out .= SubStr("0123456789abcdef", (NumGet(hash, A_Index-1, "UChar") >> 4) + 1, 1) SubStr("0123456789abcdef", (NumGet(hash, A_Index-1, "UChar") & 15) + 1, 1)
    return out
}

LIC_Hex2Bin(hex, ByRef bin) {
    static d := "0123456789ABCDEF"
    StringUpper, hex, hex
    n := StrLen(hex) // 2
    VarSetCapacity(bin, n, 0)
    Loop, %n% {
        hi := InStr(d, SubStr(hex, (A_Index-1)*2+1, 1)) - 1
        lo := InStr(d, SubStr(hex, (A_Index-1)*2+2, 1)) - 1
        NumPut(hi*16 + lo, bin, A_Index-1, "UChar")
    }
    return n
}

LIC_Base64Decode(b64, ByRef bin) {
    b64 := RegExReplace(b64, "\s")
    size := 0
    DllCall("Crypt32\CryptStringToBinary", "WStr", b64, "UInt", 0, "UInt", 0x1, "Ptr", 0, "UInt*", size, "Ptr", 0, "Ptr", 0)
    if (!size)
        return 0
    VarSetCapacity(bin, size, 0)
    if (!DllCall("Crypt32\CryptStringToBinary", "WStr", b64, "UInt", 0, "UInt", 0x1, "Ptr", &bin, "UInt*", size, "Ptr", 0, "Ptr", 0))
        return 0
    return size
}

; XOR with the same keystream the server used: SHA256(seed "|" + block index as 4 big-endian bytes)
LIC_Deobfuscate(ByRef data, len, seed, ByRef out) {
    VarSetCapacity(out, len, 0)
    pre := seed "|"
    slen := StrPut(pre, "UTF-8") - 1
    VarSetCapacity(inp, slen + 4, 0)
    StrPut(pre, &inp, slen + 1, "UTF-8")
    DllCall("LoadLibrary", "Str", "bcrypt")
    if (DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", alg, "WStr", "SHA256", "Ptr", 0, "UInt", 0) != 0)
        return 0

    VarSetCapacity(hash, 32, 0)
    i := 0, off := 0

    while (off < len) {
        NumPut((i >> 24) & 0xFF, inp, slen + 0, "UChar")
        NumPut((i >> 16) & 0xFF, inp, slen + 1, "UChar")
        NumPut((i >> 8) & 0xFF, inp, slen + 2, "UChar")
        NumPut(i & 0xFF, inp, slen + 3, "UChar")
        DllCall("bcrypt\BCryptHash", "Ptr", alg, "Ptr", 0, "UInt", 0, "Ptr", &inp, "UInt", slen + 4, "Ptr", &hash, "UInt", 32)
        j := 0
        while (j < 32 && off + j < len) {
            NumPut(NumGet(data, off + j, "UChar") ^ NumGet(hash, j, "UChar"), out, off + j, "UChar")
            j++
        }

        off += 32, i++
    }

    DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", alg, "UInt", 0)
    return len
}
