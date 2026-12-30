; ============================================================
; macro/webhook/messages/news.ahk
; What the macro tells you in the log and in Discord.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Something he should look at: a ping with a picture. The same text again within 10 minutes only changes the status message.
; Always in the log too. quiet = no short box when there is no webhook
Ping(i, quiet := false, title := "Look at your macro", fields := "") {
    static told := {}

    Notify(i)

    If (WH_On()) {
        If (told[i] and A_TickCount - told[i] < 600000) {
            WH_Status(i)
        } else {
            told[i] := A_TickCount
            WH_Event(title, i, 0xE0A13A, true, "shot", fields)
        }

        Return
    }

    If (quiet)
        Return

    MsgBox,, Kiyoko's Mighty Omega Macro, % i, 1
    Sleep, 100
    if (game := HUD_Window())
        WinActivate, ahk_id %game%
}

; What he is doing now, only in the status message
Message(i) {
    WH_Status(i)
}

; The same and in the log
Tell(i) {
    Notify(i)
    WH_Status(i)
}

; Something is missing and it continues without it: a new message, but no ping
Without(i) {
    Notify(i)
    WH_Event("Something is missing", i, 0x808080, false, "")
}

SessionNews() {
    global AutoCount, AutoName, SessionFrom, WH_S, WebFatigue
    part := IsFunc("AP_PartDone") ? Func("AP_PartDone").Call() : ""
    If (part != "") { ; in a plan, the next training goes on without the bed
        AutoCount--, Tell(part)
        Return
    }

    names := IsFunc("AP_Names") ? Func("AP_Names").Call() : ""
    Notify("Session " AutoCount " done, going to bed"), WH_Count("Sessions", WH_S.name)
    said := IsFunc("AP_Done") ? Func("AP_Done").Call() : "" ; "2 of 3" in a plan
    WH_SessionDone(AutoCount, (WebFatigue = "" ? 65 : Round(WebFatigue, 2)) "% body fatigue.", [["Training", (names = "" or !InStr(names, "+") ? AutoName : names) (said = "" ? "" : ", " said)], ["Took", WH_Time(A_TickCount - SessionFrom)], ["Attacks", WH_S.attacks - WH_S.before ""]])
}

; One message per attack with 4 pictures at most, and one more when he was gripped (owner). The pictures of the names are only in the folder.
; Attacked again within 3 minutes = the same fight, no new message
AttackNews(how, said := "") {
    global FleeFrom, AttackPic, WH_S, ClipSaid, ClipNear
    static told := 0

    text := how = "gripped" ? "You were gripped and respawned." : "You got away after " WH_Short(A_TickCount - FleeFrom) "."
    again := told and A_TickCount - told < 180000, told := A_TickCount
    Notify(text)
    If (!again)
        WH_S.attacks++, WH_Count("Count", "Attacks")
    If (how = "gripped")
        WH_Count("Count", "Gripped")
    hp := HUD_Read().hp ; 0 on the ground
    pics := ClipTake(), names := [], said := said = "" ? ClipSaid : said
    While (pics.Length() > Max(1, Min(4, ClipNear)))
        names.Push(pics.Pop())
    If (!pics.Length() and AttackPic != "")
        pics := [AttackPic]
    For _, one in names
        WH_Remove(one)
    all := pics.Clone(), sent := false
    If (!again)
        sent := WH_Event("You were attacked", (how = "gripped" ? "You were knocked." : text " Joining another server.") (said = "" ? "" : "`n" said), 0xE5484D, true, pics, hp = "" or how = "gripped" ? "" : [["HP left", Round(hp) "%"]])
    If (how = "gripped")
        WH_Event("You were gripped", text " Joining another server.", 0xE5484D, again, "shot")
    If (!sent)
        For _, one in all
            WH_Remove(one)
    AttackPic := "", WH_BedAgain(), WH_Status("Joining another server")
}
