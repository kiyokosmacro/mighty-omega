; ============================================================
; macro/webhook/messages/status.ahk
; Discord: the status message and new messages.
; Everything waits in a line and is sent in the background, the macro never stands still for it.
; One status message is edited all the time, new messages are only for what matters.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The link
; ------------------------------------------------------------

; Does the webhook still work? Asked in the background, the window does not wait for Discord. No questions at the start, the webhook and
; the user ID are in the Settings tab, and nothing to say when there is no webhook, not everyone wants one
CheckWebhook:
    ComObjError(false)
    If (WH_Url() = "")
        Return
    WebhookAsk := ComObjCreate("WinHttp.WinHttpRequest.5.1"), WebhookAt := A_TickCount
    WebhookAsk.SetTimeouts(5000, 5000, 5000, 8000), WebhookAsk.Open("HEAD", WH_Url(), true), WebhookAsk.Send()
    SetTimer, WebhookAnswer, 100
Return

WebhookAnswer:
    WebhookDone := WebhookAsk.WaitForResponse(0) ; "" = an error, no internet
    If (WebhookDone = 0 and A_TickCount - WebhookAt < 10000)
        Return
    SetTimer, WebhookAnswer, Off
    Notify(WebhookDone and WebhookAsk.Status = 200 ? "Webhook works" : "Can not reach the webhook")
    WebhookAsk := ""
Return

WH_Url() {
    return SEC_Read("Notifications", "Webhook")
}

WH_Mention() {
    IniRead, id, %SetFile%, Notifications, UserID, %A_Space%
    id := RegExReplace(id, "\D")
    return id = "" ? "" : "<@" id ">"
}

WH_On() {
    global WH_S
    return IsObject(WH_S) and !WH_S.dead and WH_Url() != ""
}

; ------------------------------------------------------------
; Start and end
; ------------------------------------------------------------

; Called when a training starts
WH_Start(name, auto := false) {
    global WH_S, WebFatigue
    WH_S := {name: name, auto: auto, hello: false, begin: A_TickCount, line: [], req: "", next: 0, id: "", note: "Starting", dirty: true, edited: 0, move: false, dead: false, session: "", attacks: 0, told: {}, pic: "", shown: "", fails: 0, bed: "", loud: false, sum: {}, before: 0}
    WebFatigue := "", WH_Tidy()
    if (WH_Url() != "") {
        SetTimer, WH_Pump, 250
        OnExit("WH_Bye")
    }
}

; The first message, when K was pressed. Nothing is sent before it, there are only questions on the screen until then
WH_Hello() {
    global WH_S
    if (!IsObject(WH_S) or WH_S.hello)
        return
    WH_S.hello := true, WH_S.begin := WH_S.tick := A_TickCount
    WH_Day() ; the summary of the last time, when its 24 hours are over
    If (WH_S.auto and BackAfter != "")
        WH_Event("Your PC restarted", "It was off for about " WH_Time(Max(60, BackAfter) * 1000) ". Auto goes on with " WH_S.name ".", 0xE0A13A, true)
    else
        WH_Event((WH_S.auto ? "Auto: " : "") WH_S.name " started", "The macro is running now. You get a message here when something happens.")
}

; The training is over: the last message says why, the status message goes away
WH_End() {
    global WH_S
    if (IsObject(WH_S))
        WH_S.ended := true, WH_S.move := true
}

; Closed with J: the status message goes away, the last message says everything about this run.
; Discord can take some seconds, so everything is hidden first and only the sending goes on. reason = Reload: the new one waits, so be quick
WH_Bye(reason := "") {
    global WH_S

    if (!WH_On() or WH_S.ended or !WH_S.hello)
        return

    WH_Vanish()
    begin := A_TickCount, quick := reason = "Reload" or reason = "Single"
    while (IsObject(WH_S.req) and A_TickCount - begin < (quick ? 500 : 2000)) {  ; one is still on the way, it can be the status message
        WH_Answer()
        Sleep, 20
    }

    item := {json: WH_Payload(WH_Embed((WH_S.auto ? "Auto: " : "") WH_S.name " is closed", "The macro was closed. This was the whole run.", 0x808080, WH_Total())), files: []}
    size := WH_Body(item, body, type)

    try {
        req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        req.Open("POST", WH_Url() "?with_components=true", true)
        arr := ComObjArray(0x11, size)
        DllCall("RtlMoveMemory", "Ptr", NumGet(ComObjValue(arr) + 8 + A_PtrSize, "Ptr"), "Ptr", &body, "Ptr", size)
        req.SetRequestHeader("Content-Type", type)
        req.Send(arr)
        if (WH_S.id != "") {
            gone := ComObjCreate("WinHttp.WinHttpRequest.5.1")
            gone.Open("DELETE", WH_Url() "/messages/" WH_S.id, true), gone.Send()
        }

        req.WaitForResponse(quick ? 1 : 3)
        if (WH_S.id != "" and !quick)
            gone.WaitForResponse(1)
    }
}

; It looks closed at once: no log, no tray icon, PvP works again. The new name lets the macro be opened again right away
WH_Vanish() {
    global LogHwnd, LogKeysHwnd
    DllCall("KillTimer", "Ptr", LogHwnd, "Ptr", 7) ; LogHover, it would touch the icon again
    DllCall("ShowWindow", "Ptr", LogKeysHwnd, "Int", 0), DllCall("ShowWindow", "Ptr", LogHwnd, "Int", 0)
    Menu, Tray, NoIcon
    TrainingMark(false)
    DllCall("SetWindowText", "Ptr", A_ScriptHwnd, "Str", "Kiyoko's Macro is closing")
}

; ------------------------------------------------------------
; Messages
; ------------------------------------------------------------

; What he is doing right now, only in the status message
WH_Status(note, pic := false) {
    global WH_S
    if (!WH_On())
        return

    WH_Hello()
    if (pic) {
        WH_Remove(WH_S.pic)
        WH_S.pic := WH_Shot()
    }

    if (note != "")
        WH_S.note := note
    WH_S.dirty := true
}

; A new message. pic = "shot" (take one now), the path of a picture, a list of pictures or ""
WH_Event(title, text, color := 0x4A90D9, ping := false, pic := "shot", fields := "") {
    global WH_S

    if (!WH_On())
        return false

    WH_Hello()
    files := IsObject(pic) ? pic : []

    if (!IsObject(pic) and pic != "") {
        file := pic = "shot" ? WH_Shot() : pic
        if (file != "")
            files.Push(file)
    }

    content := ping ? WH_Mention() : ""

    Loop
    {
        part := [], size := 0

        while (files.Length() and part.Length() < 10) {
            FileGetSize, now, % files[1]
            if (part.Length() and size + now > 8000000)
                break

            size += now, part.Push(files.RemoveAt(1))
        }

        image := []
        for i, one in part
            image.Push("km_" i "." WH_Ext(one))
        WH_S.line.Push({method: "POST", path: "?with_components=true", json: WH_Payload(WH_Embed(title, text, color, fields, image, content)), files: part, tries: 0})
        content := ""
    } until (!files.Length())
    WH_S.move := true
    return true
}
