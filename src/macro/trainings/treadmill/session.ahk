; ============================================================
; macro/trainings/treadmill/session.ahk
; One session: presses the keys or clicks the circles that show up. Weight uses it too.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; One session, from the click on the green hand until the menu is back. Presses the keys that show up.
; At restAt % stamina it presses nothing for 9 seconds. Returns {why, keys}
TM_Run(fatigue, restAt, weights := false) {  ; weights = true: clicks the yellow circles, rests 7 seconds
    r := {why: "", keys: 0}, begin := A_TickCount, started := false, looked := 0, lostAt := 0, restTill := 0, ranFrom := 0
    last := {key: "", x: 0, y: 0}, lastAt := 0, restFor := weights ? 7000 : 9000

    Loop {
        now := A_TickCount

        if (now - looked > (lostAt ? 30 : started and now - ranFrom > 58000 ? 150 : 500)) {  ; more often when the 60 seconds are almost over
            looked := now, state := TM_Look().state

            if (state = "run") {
                if (!started)
                    TM_Log("running after " now - begin " ms"), ranFrom := now
                started := true, lostAt := 0
            } else if (state = "stat" or state = "level") {
                r.why := started ? "done" : "did not start"
                return r
            } else if (state = "start") {
                if (now - begin > 3500) {
                    r.why := started ? "done" : "did not start"
                    return r
                }
            } else {
                lostAt := lostAt ? lostAt : now

                ; the game puts him off after a session. The hotbar is only there when he is off, so no need to wait
                if (started and now - lostAt > 90 and INV_Look()) {
                    r.why := "ended"
                    return r
                }

                if (now - lostAt > (started ? 3000 : 9000)) {
                    r.why := started ? "ended" : "did not start"
                    return r
                }
            }

            if (!lostAt and SPFatigueHit(fatigue)) {
                r.why := "body fatigue"
                return r
            }

            stam := lostAt ? "" : HUD_Read().stam

            if (started and stam != "" and stam <= restAt and now > restTill) {
                Notify("Stamina is " Round(stam) "%, waiting " restFor // 1000 " seconds")
                TM_Log("rest at " Round(stam, 1))
                restTill := now + restFor
            }
        }

        if (now - begin > 150000) {
            r.why := "too long"
            return r
        }

        if (weights and started and A_TickCount > restTill) {
            s := HUD_Grab(), k := s ? TM_Circle(s) : ""
            HUD_Free(s)

            ; the same spot again so soon is the circle that was just clicked
            if (k and !(Abs(k.x - last.x) < 8 and Abs(k.y - last.y) < 8 and A_TickCount - lastAt < 400)) {
                TM_Click(k, true)
                r.keys++, last := k, lastAt := A_TickCount
                Notify("Clicked a circle, " r.keys)
                TM_Log("circle at " k.x "," k.y)
            }
        } else if (started and A_TickCount > restTill) {
            s := HUD_Grab(), k := s ? TM_Key(s) : ""
            HUD_Free(s)

            ; the same key on the same spot is most likely the one that was just pressed
            if (k and !(k.key = last.key and Abs(k.x - last.x) < 6 and Abs(k.y - last.y) < 6 and A_TickCount - lastAt < 400)) {
                Sendinput, % sw(k.key)
                r.keys++, last := k, lastAt := A_TickCount
                Notify("Send, " k.key " , " r.keys)
                TM_Log("key " k.key " at " k.x "," k.y " score " Round(k.score, 2))
            }
        }

        Sleep, 15
    }
}

; Saves what is on the screen, only with DevMode=1, to see why something was not found
TM_Picture(name) {
    global DevMode
    if (DevMode != 1 or !(s := HUD_Grab()))
        return

    if (WH_Save(s, LogDir "\Pictures\" name ".png", 9999, 0)) {
        TM_Log("picture saved: " name)
    }

    HUD_Free(s)
}

; Timings for the owner, only with DevMode=1
TM_Log(text) {
    global DevMode
    if (DevMode = 1)
        FileAppend, % A_TickCount " " text "`n", %LogDir%\treadmill.txt
}
