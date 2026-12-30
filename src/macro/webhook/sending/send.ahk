; ============================================================
; macro/webhook/sending/send.ahk
; Sends the messages one after the other, and handles the answers.
; Discord: 10 pictures and 10 MB for one message, about 5 messages in 2 seconds. This stays at 8 MB and one per second.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The line
; ------------------------------------------------------------

; One step: look at the answer of the last request or send the next one
WH_Pump() {
    global WH_S
    static busy := false
    if (busy or !IsObject(WH_S))
        return

    busy := true
    WH_Tick(), WH_BedLook()
    if (IsObject(WH_S.req))
        WH_Answer()
    else if (WH_S.hello and !WH_S.dead and A_TickCount >= WH_S.next)
        WH_Next()
    busy := false
}

WH_Next() {
    global WH_S, WebFatigue

    now := A_TickCount

    if (WH_S.line.Length()) {
        item := WH_S.line[1]
        if (item.kind = "final") {  ; there is no status message right now = a new one
            item.method := WH_S.id = "" ? "POST" : "PATCH", item.path := (WH_S.id = "" ? "" : "/messages/" WH_S.id) "?with_components=true"
            item.json := WH_S.id = "" ? item.post : SubStr(item.edit, 1, -1) ",""attachments"":[" (item.files.Length() ? "{""id"":0,""filename"":""km_1." WH_Ext(item.files[1]) """}" : "") "]}"
        }

        WH_Send(item)
    }
    else if (WH_S.move) {  ; the status goes to the bottom again, below the new message
        WH_S.move := false, WH_S.dirty := true, WH_S.edited := 0
        if (WH_S.id != "") {
            id := WH_S.id, WH_S.id := ""
            WH_Send({kind: "gone", method: "DELETE", path: "/messages/" id, json: "", files: [], tries: 0})
        }
    } else if (WH_S.ended)
        return
    else if ((WH_S.dirty and now - WH_S.edited > 10000) or now - WH_S.edited > 60000) {
        files := WH_S.pic != "" ? [WH_S.pic] : [], WH_S.pic := "", new := WH_S.id = ""
        if (files.Length())
            WH_S.shown := "km_1." WH_Ext(files[1])
        else if (new)
            WH_S.shown := ""
        bed := WH_S.bed, title := WH_S.name (WH_S.waiting ? " is waiting" : " is running"), text := WH_S.note, fields := WH_Fields()

        if (IsObject(bed) and !WH_S.waiting) {  ; waiting = Auto has no money
            title := bed.at = "" ? "Going to bed" : "Sleeping", text := (bed.at = "" ? "On the way to a bed." : "Went to bed at <t:" bed.at ":t>.") (text = "" ? "" : "`n" text), fields := []
            if (WebFatigue != "")
                fields.Push(["Body fatigue", Round(WebFatigue, 2) "%"])
            if (bed.at != "")
                fields.Push(["Sleeping for", WH_Time(now - bed.tick)])
        } else if (WH_S.id = "" and WH_S.loud and WH_S.session != "")
            title := "Session " WH_S.session " starts"
        embed := WH_Embed(title, text, 0xFFFFFF, fields, WH_S.shown)  ; an edit keeps the picture that is there
        WH_S.dirty := false, WH_S.edited := now
        json := WH_Payload(embed, !WH_S.loud, !new)
        if (!new and files.Length())  ; the new picture takes the place of the old one
            json := SubStr(json, 1, -1) ",""attachments"":[{""id"":0,""filename"":""km_1." WH_Ext(files[1]) """}]}"
        WH_Send({kind: "status", method: new ? "POST" : "PATCH", path: (new ? "?wait=true&" : "/messages/" WH_S.id "?") "with_components=true", json: json, files: files, tries: 0})
    }
}

; Waits until everything is sent, at most ms. For when the PC is shut down
WH_Flush(ms) {
    global WH_S
    begin := A_TickCount
    while (WH_On() and (WH_S.line.Length() or IsObject(WH_S.req)) and A_TickCount - begin < ms)
        Sleep, 100
}

; ------------------------------------------------------------
; One message
; ------------------------------------------------------------

WH_Send(item) {
    global WH_S

    url := WH_Url()
    if (url = "")
        return

    size := WH_Body(item, body, type)

    try {
        req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        req.Open(item.method, url item.path, true)
        req.SetTimeouts(5000, 10000, 60000, 30000)

        if (size) {
            arr := ComObjArray(0x11, size)
            DllCall("RtlMoveMemory", "Ptr", NumGet(ComObjValue(arr) + 8 + A_PtrSize, "Ptr"), "Ptr", &body, "Ptr", size)
            req.SetRequestHeader("Content-Type", type)
            req.Send(arr)
        } else
            req.Send()
    }

    WH_S.req := {com: req, item: item, at: A_TickCount}
}

; The bytes to send: only the text, or the text and the pictures
WH_Body(item, ByRef body, ByRef type) {
    if (item.json = "")
        return 0

    if (!item.files.Length()) {
        type := "application/json"
        VarSetCapacity(body, StrPut(item.json, "UTF-8"), 0)
        return StrPut(item.json, &body, "UTF-8") - 1
    }

    line := "----km" A_TickCount "x", type := "multipart/form-data; boundary=" line, parts := [], size := 0
    parts.Push({text: "--" line "`r`nContent-Disposition: form-data; name=""payload_json""`r`nContent-Type: application/json`r`n`r`n" item.json "`r`n"})

    for i, file in item.files
        if (FileExist(file)) {
            parts.Push({text: "--" line "`r`nContent-Disposition: form-data; name=""files[" i - 1 "]""; filename=""km_" i "." WH_Ext(file) """`r`nContent-Type: image/" (WH_Ext(file) = "png" ? "png" : "jpeg") "`r`n`r`n"})
            parts.Push({file: file}), parts.Push({text: "`r`n"})
        }
    parts.Push({text: "--" line "--`r`n"})

    for _, p in parts {
        if (p.file != "") {
            FileGetSize, n, % p.file
            p.size := n
        } else
            p.size := StrPut(p.text, "UTF-8") - 1
        size += p.size
    }

    VarSetCapacity(body, size + 8, 0), at := 0

    for _, p in parts {
        if (p.file != "") {
            f := FileOpen(p.file, "r")
            f.Pos := 0, f.RawRead(&body + at + 0, p.size), f.Close()
        } else
            StrPut(p.text, &body + at, p.size + 1, "UTF-8")
        at += p.size
    }

    return size
}

WH_Answer() {
    global WH_S

    r := WH_S.req, item := r.item, status := 0, text := "", wait := 0
    done := ""
    try done := r.com.WaitForResponse(0)
    if (done != "" and !done and A_TickCount - r.at < 90000)  ; still on the way. "" = an error, no internet
        return
    try {
        status := r.com.Status
        text := r.com.ResponseText
    }

    WH_S.req := "", WH_S.next := A_TickCount + 1000, first := WH_S.line[1] = item

    if (status >= 200 and status < 300) {
        WH_S.fails := 0
        if (item.kind = "status" and item.method = "POST")
            if (RegExMatch(text, """id"":\s*""(\d+)"",\s*""channel_id""", m) or RegExMatch(text, """id"":\s*""(\d+)""", m))
                WH_S.id := m1
        if (item.kind = "status" and item.method = "POST" and WH_S.loud)
            WH_S.loud := false, WH_S.dirty := true  ; "Session 2 starts" turns into "is running"
        if (item.kind = "final")
            WH_S.id := "", WH_S.shown := "", WH_S.edited := 0, WH_S.dirty := true
        for _, file in item.files
            WH_Remove(file)
        if (first)
            WH_S.line.RemoveAt(1)
        return
    }

    if (item.kind = "status" and item.files.Length() and WH_S.pic = "" and status != 413)
        WH_S.pic := item.files[1]  ; for the next try

    if (status = 429) {  ; too fast, Discord says how long to wait
        if (RegExMatch(text, """retry_after"":\s*([\d.]+)", m))
            wait := m1 * 1000
        WH_S.next := A_TickCount + Min(Max(wait + 500, 2000), 600000), WH_S.dirty := true
        return
    }

    if (item.kind = "gone")
        return
    if (status = 404 and (item.kind = "status" or item.kind = "final") and item.method = "PATCH") {  ; somebody deleted the status message
        WH_S.id := "", WH_S.dirty := true, WH_S.edited := 0
        return
    }

    if (status = 401 or status = 403 or status = 404) {
        WH_S.dead := true
        Notify("Discord does not know your webhook anymore")
        return
    }

    if (status = 413 and item.files.Length()) {  ; too big after all: the text is more important
        item.files := []
        for _, part in ["json", "edit", "post"]
            item[part] := RegExReplace(item[part], ",\{""type"":12,""items"":\[.*?\]\}")
        return
    }

    if (status = 400 and item.kind = "status" and WH_S.shown != "") {  ; maybe the old picture is gone: again without it
        WH_Remove(WH_S.pic), WH_S.pic := "", WH_S.shown := "", WH_S.dirty := true
        return
    }

    if (status >= 400 and status < 500) {  ; it will never take this one
        Notify("Discord did not take a message (" status ")")
        if (first)
            WH_S.line.RemoveAt(1)
        return
    }

    ; no internet or Discord is down: try again, slower every time. The messages wait, the oldest go when there are too many
    WH_S.fails++, WH_S.next := A_TickCount + Min(300000, 3000 * 2 ** Min(WH_S.fails, 7)), WH_S.dirty := true
    while (WH_S.line.Length() > 30)
        WH_S.line.RemoveAt(1)
}

; ------------------------------------------------------------
; The Send test button
; ------------------------------------------------------------

; The Send test button. Sends right away, not in the line, and says what happened
WH_Test() {
    file := WH_Shot(), image := file = "" ? "" : "km_1." WH_Ext(file), status := 0, done := ""
    item := {json: WH_Payload(WH_Embed("It works", "Your webhook is connected. This was only a test.", 0x4A90D9, "", image, WH_Mention())), files: file = "" ? [] : [file]}
    size := WH_Body(item, body, type)

    try {
        req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        req.Open("POST", WH_Url() "?with_components=true", true), req.SetTimeouts(5000, 10000, 30000, 15000)
        arr := ComObjArray(0x11, size)
        DllCall("RtlMoveMemory", "Ptr", NumGet(ComObjValue(arr) + 8 + A_PtrSize, "Ptr"), "Ptr", &body, "Ptr", size)
        req.SetRequestHeader("Content-Type", type), req.Send(arr), at := A_TickCount

        Loop {
            done := req.WaitForResponse(0)
            if (done = "" or done or A_TickCount - at > 30000)
                break

            Sleep, 50
        }

        if (done)
            status := req.Status
    }

    WH_Remove(file)
    if (status >= 200 and status < 300)
        return "Test sent, look in Discord"
    if (status = 401 or status = 403 or status = 404)
        return "Discord does not know this webhook, copy the link again"
    if (status = 429)
        return "Too many messages, wait a bit and try again"

    return status ? "Discord did not take the test (" status ")" : "No answer from Discord, check your internet"
}
