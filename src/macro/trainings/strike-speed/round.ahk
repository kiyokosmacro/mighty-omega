; ============================================================
; macro/trainings/strike-speed/round.ahk
; One round: uses the item and punches every glove until it is used up.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The round
; ------------------------------------------------------------

; One Strike Speed item, from using it until it is gone. Starts with the item in the hand, the glove
; is only punched with the style. Returns {why, punches, blind, heavy, gap}.
SSTrain(slot, fatigue) {
    static patience := 1200
    static react := [360, 520] ; learned: how long a glove stays after an M1 and after an M2 (ping)

    r := {why: "", punches: 0, blind: 0, heavy: 0, gap: 0}
    last := "", misses := 0, again := 0, gone := 0, first := 0, retried := false, unseen := 0, tries := 0
    combo := 0, m1At := 0, clicked := 0, hitAt := 0 ; combo = M1s in a row
    If (!SSUse(slot, patience)) {
        r.why := "could not equip the style"
        Return r
    }

    looks := 0, pre := 0, preHeavy := false, preSeen := 0, preUsed := false, early := false
    seen := A_TickCount, looked := A_TickCount

    Loop {
        g := HUD_Glove(last, Mod(++looks, 8) != 0) ; the whole screen only now and then

        ; An early punch is on its way (see below): do not click again, it hits the glove by itself
        If (pre) {
            If (g) {
                If (!preSeen)
                    SSLog("glove at " g.x "," g.y ", " A_TickCount - pre " ms after the early punch")
                preSeen := A_TickCount, last := g, seen := A_TickCount, gone := 0
                If (A_TickCount - pre < react[preHeavy ? 2 : 1] * 1.25 + 60) {
                    Sleep, 10
                    Continue
                }

                SSLog("the early punch did not hit"), pre := 0
            } else If (preSeen and A_TickCount - preSeen >= 200) {
                SSLog("the early punch hit, gone after " preSeen - pre)
                r.punches++, r.heavy += preHeavy, pre := 0, preUsed := false, misses := 0
            } else If (!preSeen and A_TickCount - pre > 700) {
                pre := 0
            }
        }

        ; Measured: the next M1 (or the M2 after 4 M1s) has to land within 1.34 s after the last M1. Later
        ; he is stunned until about 1.65 s and nothing works, not even an M2 (1 of 8).
        since := A_TickCount - m1At
        If (since >= 1690)
            combo := 0
        again2 := first and tries, heavy := !again2 and combo >= 4

        If (g and combo and since >= 1318 and !again2) {
            If (!first) {
                first := A_TickCount, tries := 0
                SSLog("glove at " g.x "," g.y ", " first - hitAt " ms after the last hit, waiting for the stun")
            }

            last := g, seen := A_TickCount, gone := 0
            HUD_KeepMouse(g.x, g.y)
            Sleep, 10
            Continue
        }

        If (g) {
            If (!first) {
                first := A_TickCount ; since when this glove is there
                tries := 0
                SSLog("glove at " g.x "," g.y ", " (hitAt ? first - hitAt : "-") " ms after the last hit")
            }

            last := g, seen := A_TickCount, gone := 0, unseen := 0
            SSPunch(g, heavy)
            clicked := A_TickCount, hit := false, away := 0, tries++, kind := heavy ? 2 : 1

            ; one punch for one glove. The bag swings, so it moves: that is still the same glove. It is
            ; only done when it is really gone for a moment, an arm in front of it takes less long
            Loop {
                Sleep, 20
                now := HUD_Glove(last)
                If (now)
                    last := now, away := 0
                else If (!away)
                    away := A_TickCount
                hit := away and A_TickCount - away >= 200
            } Until (hit or (!away and A_TickCount - clicked > react[kind] * 1.25 + 40))
            stays := (away ? away : A_TickCount) - clicked
            If (!hit) ; maybe only the ping is higher than before
                react[kind] := Min(700, react[kind] * 1.1)
            SSLog((heavy ? "M2 " : "M1 " combo + 1 " ") (hit ? "hit, gone after " : "NO hit after ") stays (tries > 1 ? ", try " tries : ""))

            If (hit) { ; many clicks did nothing and then it is gone: it went away by itself, that was no punch
                If (clicked - first < 1500) {
                    r.punches++, r.heavy += heavy, hitAt := clicked
                    If (tries = 1) ; after more tries it is not clear which one did it
                        react[kind] := react[kind] * 0.7 + Max(200, stays) * 0.3
                    If (m1At)
                        r.gap := Max(r.gap, clicked - m1At)
                    combo := heavy ? 0 : tries > 1 ? 1 : combo + 1, m1At := clicked
                }

                misses := 0, first := 0, preUsed := false, early := false
            } else If (++misses >= 4) {
                misses := 0, combo := 0
                If (++again > 4) {
                    r.why := "the glove does not react"
                    Return r
                }

                If (!SSStyle()) { ; never click with something else in the hand
                    r.why := "could not equip the style"
                    Return r
                }
            }

            Continue
        }

        first := 0, quiet := A_TickCount - seen
        If (last)
            HUD_KeepMouse(last.x, last.y) ; ready for the next one

        ; A punch needs 0.3 s to land (M2 0.5 s). When there is no glove shortly before the combo ends, punch
        ; now: it keeps the combo, and the glove (never later than 1.4 s) shows up while the fist is moving.
        since := A_TickCount - m1At

        If (combo and last and !pre and !preUsed and since >= 1265 and since < 1318) {
            preHeavy := combo >= 4
            SSPunch(last, preHeavy)
            pre := A_TickCount, preSeen := 0, preUsed := true, r.blind++
            SSLog((preHeavy ? "M2" : "M1 " combo + 1) " early, " pre - m1At " ms after the last M1")
            combo := preHeavy ? 0 : combo + 1, m1At := pre, clicked := pre, hitAt := pre
        }

        ; never punch just because the glove is late: he is stunned after it and the real one is missed.
        ; Only after a long time, then something most likely covers it
        If (r.punches and unseen < 3 and A_TickCount - clicked >= 4000 and SSHasItem()) {
            SSPunch(last, heavy)
            If (m1At and !unseen)
                r.gap := Max(r.gap, A_TickCount - m1At)
            clicked := A_TickCount, unseen++, r.blind++, r.heavy += heavy
            SSLog((heavy ? "M2" : "M1 " combo + 1) " without seeing the glove")
            combo := heavy ? 0 : combo + 1, m1At := clicked
        }

        ; Reading takes about 0.1 s. The next glove never comes sooner than 0.75 s after a punch, so
        ; look right after a punch, or when the glove is so late that it does not matter anymore
        If (A_TickCount - clicked < 600 or A_TickCount - clicked > 1700) and (SPFatigueHit(fatigue)) {
            r.why := "body fatigue"
            Return r
        }

        since := A_TickCount - clicked

        ; Is the item gone? A look takes 0.1 s, so only when no glove can come: once 0.6 s after a punch,
        ; while an early punch is on its way, and when a glove is long overdue.
        If (!early and since > 600 and since < 680) or (pre and !preSeen and A_TickCount - pre < 150) or gone or (since > 1100 and !combo and r.punches) or (since > 1500 and r.punches) or (quiet > 2500) {
            If (A_TickCount - looked > (gone ? 60 : 250)) {
                early := true, has := SSHasItem(), looked := A_TickCount
                gone := has = 0 ? gone + 1 : 0
                If (has = 0 or has = "")
                    SSLog("item look: " (has = "" ? "can not read" : "gone") ", " since " ms after the last punch")
                If (gone >= 2) {
                    r.why := "used up"
                    Return r
                }
            }
        }

        If (quiet > 12000) {
            ; no glove at all: the first click was most likely lost, so use it one more time
            If (r.punches or retried or !INV_DrinkSlot("Strike Speed") or INV_Equip(slot) != 1) {
                r.why := "no glove"
                Return r
            }

            retried := true, patience := 3000 ; maybe the style came too early, so wait longer from now on
            SSLog("no glove, using it again")
            If (!SSUse(slot, patience)) {
                r.why := "could not equip the style"
                Return r
            }

            seen := A_TickCount
        }

        Sleep, 15
    }
}

; ------------------------------------------------------------
; Using and punching
; ------------------------------------------------------------

; Uses the item with ONE click and takes the style (slot 1) in the hand. A second click with the item
; in the hand would throw it away. Returns true when the style is out.
SSUse(slot, patience) {
    c := HUD_Client(HUD_Window())
    HUD_Click(c.w * 0.125, c.h * 0.8, true) ; on the floor, not on the pad
    SSLog("used the item")
    begin := A_TickCount
    Loop { ; it needs a moment, but do not miss the first glove
        Sleep, 50
    } Until (A_TickCount - begin > patience or (A_TickCount - begin > 500 and HUD_Glove()))
    ok := SSStyle()
    SSLog("style in the hand: " ok)
    Return ok
}

; Clicks the mouse on the glove, heavy = M2. Fast when the mouse is already there.
SSPunch(g, heavy := false) {
    c := HUD_Client(HUD_Window()), old := A_CoordModeMouse, delay := A_MouseDelay
    CoordMode, Mouse, Screen
    SetMouseDelay, -1 ; every ms counts here, the combo ends 1.34 s after the last M1
    MouseGetPos, mx, my
    If (Abs(mx - c.x - g.x) > g.size * 0.25 or Abs(my - c.y - g.y) > g.size * 0.25) {
        MouseMove, % c.x + g.x, % c.y + g.y, 0
        Sleep, 10
    }

    If (HUD_Front())
        Click, % heavy ? "Right" : "Left"
    SetMouseDelay, %delay%
    CoordMode, Mouse, %old%
}

; ------------------------------------------------------------
; Log
; ------------------------------------------------------------

; Timings for the owner, only with DevMode=1
SSLog(text) {
    global DevMode
    If (DevMode = 1)
        FileAppend, % A_TickCount " " text "`n", %LogDir%\strike-speed.txt
}
