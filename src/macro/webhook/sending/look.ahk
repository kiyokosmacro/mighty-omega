; ============================================================
; macro/webhook/sending/look.ahk
; How a message looks: title, values in columns, pictures and the footer.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The box
; ------------------------------------------------------------

; One box in the new Discord style: title, text, the values, pictures, and the footer with the links, the time and the ping.
; A normal embed can not have links or a ping in the footer, and this style has no columns
WH_Embed(title, text, color, fields := "", images := "", mention := "") {
    dot := " " Chr(8226) " ", list := ""
    body := "### " SubStr(title, 1, 250) "`n" SubStr(text, 1, 1500) WH_Values(fields)
    if (images != "" and !IsObject(images))
        images := [images]
    if (IsObject(images))
        for _, one in images
            list .= (list = "" ? "" : ",") "{""media"":{""url"":""attachment://" one """}}"
    foot := "-# " Chr(169) " Kiyoko's Macro" dot "[Discord](https://discord.gg/wBScGvQdJY)" dot "[GitHub](https://github.com/kiyokosmacro/mighty-omega)" dot "<t:" WH_Unix(A_NowUTC) ":t>" (mention = "" ? "" : dot mention)
    return "{""type"":17,""accent_color"":" Format("{:d}", color) ",""components"":[{""type"":10,""content"":" WH_Text(body) "}" (list = "" ? "" : ",{""type"":12,""items"":[" list "]}") ",{""type"":10,""content"":" WH_Text(foot) "}]}"
}

; Every address needs with_components=true, or Discord ignores the box
WH_Payload(box, quiet := false, edit := false) {
    out := "{""flags"":" 32768 + (quiet and !edit ? 4096 : 0) ",""components"":[" box "],""allowed_mentions"":{""parse"":[""users""]}"
    if (!edit)
        out .= ",""username"":""Kiyoko's Macro"",""avatar_url"":""https://raw.githubusercontent.com/kiyokosmacro/mighty-omega/main/assets/logos/background/logo.png"""
    return out "}"
}

; ------------------------------------------------------------
; Values
; ------------------------------------------------------------

WH_Fields(over := false) {
    global WH_S, WebFatigue
    f := []
    if (WH_S.session != "")
        f.Push(["Session", WH_S.session ""])
    if (WebFatigue != "")
        f.Push(["Body fatigue", Round(WebFatigue, 2) "%"])
    f.Push([over ? "Ran for" : "Running for", WH_Time(A_TickCount - WH_S.begin)])
    if (WH_S.attacks)
        f.Push(["Attacks", WH_S.attacks ""])
    return f
}

; Short lines that belong together: "Ran for 2 h 10 min", below it "3 sessions - 1 attack". Looks the same on a phone and on a PC.
; Columns made of spaces broke on phones, and this kind of message has no real ones. A line ends before it is too wide for a phone
WH_Values(fields) {
    static after := {"Trained": ["trained", 1], "Slept": ["slept", 1], "Sessions done": ["session", 2, "s"], "Attacks": ["attack", 2, "s"], "Gripped": ["gripped", 2], "Rejoined": ["rejoined", 2], "Tries": ["tr", 2, "ies", "y"], "Body fatigue": ["body fatigue", 3], "HP left": ["HP left", 3]}
    if (!IsObject(fields) or !fields.Length())
        return ""

    out := "", line := "", wide := 0, group := 0, dot := " " Chr(8226) " "
    for _, f in fields {
        how := after[f[1]]
        if (how) ; the number first
            text := how[1] (f[2] = "1" ? how[4] : how[3]), one := "**" f[2] "** " text, w := WH_Wide(f[2], true) + WH_Wide(" " text), now := how[2]
        else ; every other one has its own line, the name first
            one := f[1] " **" f[2] "**", w := WH_Wide(f[1] " ") + WH_Wide(f[2], true), now := 0

        if (line != "" and now and now = group and wide + w + 100 <= 1650) ; 1650 = 264 pixels, a small phone has about 270
            line .= dot one, wide += w + 100
        else
            out .= line = "" ? "" : "`n" line, line := one, wide := w
        group := now
    }

    return "`n" out "`n" line ; one empty line above
}

; How wide a text is in Discord, in 1/100 of the font size. The letters from the space to the ~ of gg sans
WH_Wide(t, bold := false) {
    static thin := StrSplit("22,23,35,63,56,70,61,18,31,31,40,49,24,41,24,44,58,36,52,55,56,54,54,46,53,54,24,24,49,49,49,48,91,64,61,64,66,56,55,67,67,24,51,61,56,84,68,68,61,68,62,56,53,67,60,82,59,59,55,31,44,31,45,51,27,51,55,50,55,51,34,50,54,23,23,49,25,81,53,53,55,55,38,45,38,53,47,70,46,47,44,35,24,35,49", ",")
        , thick := StrSplit("22,29,45,69,60,76,64,23,35,35,41,49,28,42,26,45,60,42,56,57,59,57,57,51,57,57,26,28,49,49,49,53,91,70,62,65,68,59,57,71,70,29,55,66,57,88,73,71,64,71,66,59,61,71,67,87,68,63,59,35,45,35,49,52,30,53,56,51,56,53,37,52,56,26,26,53,30,82,55,55,56,56,41,46,39,55,50,75,51,50,47,39,25,39,49", ",")
    sum := 0
    Loop, Parse, t
        i := Asc(A_LoopField) - 31, n := bold ? thick[i] : thin[i], sum += n ? n : 55
    return sum
}

; ------------------------------------------------------------
; Text
; ------------------------------------------------------------

WH_Text(t) {
    t := StrReplace(t, "\", "\\"), t := StrReplace(t, """", "\""")
    t := StrReplace(t, "`r"), t := StrReplace(t, "`n", "\n"), t := StrReplace(t, "`t", " ")
    return """" RegExReplace(t, "[\x00-\x1F]") """"
}

; For short things, with the seconds: 44 s, 1 min 44 s, 5 min
WH_Short(ms) {
    s := Round(ms / 1000), m := s // 60, s := Mod(s, 60)
    return m >= 60 ? WH_Time(ms) : m ? m " min" (s ? " " s " s" : "") : s " s"
}

WH_Time(ms) {
    m := Floor(ms / 60000), h := Floor(m / 60), d := Floor(h / 24)
    return d ? d " d " Mod(h, 24) " h" : h ? h " h " Mod(m, 60) " min" : m " min"
}
