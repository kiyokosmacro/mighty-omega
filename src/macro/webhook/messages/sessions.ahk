; ============================================================
; macro/webhook/messages/sessions.ahk
; Auto: every session and every sleep has its own message. It is edited until that part is over,
; then it stays like that and the next part gets a new one.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Session
; ------------------------------------------------------------

; The status message is over: it gets its last text and stays, the next one is a new message
WH_Finish(title, text, color, pic := "", fields := "") {
    global WH_S
    if (!WH_On())
        return
    WH_Hello()
    file := pic = "shot" ? WH_Shot() : "", image := file = "" ? "" : "km_1." WH_Ext(file), box := WH_Embed(title, text, color, fields, image)
    WH_S.line.Push({kind: "final", edit: WH_Payload(box, false, true), post: WH_Payload(box), files: file = "" ? [] : [file], tries: 0})
    WH_Remove(WH_S.pic), WH_S.pic := "", WH_S.note := "", WH_S.loud := true, WH_S.dirty := true
}

; Auto, session n is over. fields = its values
WH_SessionDone(n, text, fields) {
    global WH_S
    WH_Finish("Session " n " done, going to bed", text, 0x4A90D9, "shot", fields)
    WH_S.before := WH_S.attacks, WH_ToBed()
}

; ------------------------------------------------------------
; Bed
; ------------------------------------------------------------

; The status message is about the bed now. He sleeps when the body fatigue goes down for the first time
WH_ToBed() {
    global WH_S, WebFatigue
    if (!IsObject(WH_S.bed))
        WH_S.bed := {at: "", tick: 0, top: WebFatigue}, WH_S.note := "", WH_S.dirty := true
}

WH_BedLook() {
    global WH_S, WebFatigue
    if (!IsObject(WH_S.bed) or WH_S.bed.at != "" or WebFatigue = "")
        return
    if (WH_S.bed.top = "" or WebFatigue > WH_S.bed.top)
        WH_S.bed.top := WebFatigue
    else if (WebFatigue < WH_S.bed.top - 0.3)
        WH_S.bed.at := WH_Unix(A_NowUTC), WH_S.bed.tick := A_TickCount, WH_S.dirty := true
}

; Attacked or the game was closed: he is not in the bed anymore, but still has to go
WH_BedAgain() {
    global WH_S, WebFatigue
    if (IsObject(WH_S.bed))
        WH_S.bed := {at: "", tick: 0, top: WebFatigue}, WH_S.dirty := true
}

; It was no bed, he still trains
WH_NoBed() {
    global WH_S
    WH_S.bed := "", WH_S.dirty := true
}

; Body fatigue is 0: the bed message is over, the one for the next session starts
WH_Slept() {
    global WH_S
    bed := WH_S.bed
    WH_Finish("Slept", (IsObject(bed) and bed.at != "" ? "Went to bed at <t:" bed.at ":t>.`n" : "") "Body fatigue reached 0 at <t:" WH_Unix(A_NowUTC) ":t>.", 0x4A90D9, "", IsObject(bed) and bed.at != "" ? [["Slept for", WH_Time(A_TickCount - bed.tick)]] : "")
    WH_S.bed := ""
}

; ------------------------------------------------------------
; The whole run
; ------------------------------------------------------------

; Everything of this run, for the last message
WH_Total() {
    global WH_S, WebFatigue
    if (!WH_S.auto)
        return WH_Fields(true)

    sum := WH_S.sum, f := [["Ran for", WH_Time(A_TickCount - WH_S.begin)]]
    for _, v in [["Trained", "Time"], ["Slept", "Sleeping"]]
        f.Push([v[1], WH_Time((sum[v[2]] ? sum[v[2]] : 0) * 1000)])
    f.Push(["Sessions done", (sum.Sessions ? sum.Sessions : 0) ""], ["Attacks", WH_S.attacks ""], ["Gripped", (sum.Gripped ? sum.Gripped : 0) ""])
    if (sum.Rejoined)
        f.Push(["Rejoined", sum.Rejoined ""])
    if (WebFatigue != "")
        f.Push(["Body fatigue", Round(WebFatigue, 2) "%"])
    return f
}
