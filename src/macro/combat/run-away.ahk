; ============================================================
; macro/combat/run-away.ahk
; Runs away until the fight is over.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The fight
; ------------------------------------------------------------

; Runs around until the fight is over. Gives "gripped" (he was on the ground until the tag was gone) or "gone".
; Hard hits make the screen dark red and the tag can not be seen for a moment, so it has to be gone for 2 seconds.
; Presses nothing while he is knocked or gripped
; back = he trains, so the bag or the machine is in front of him: half a turn first
RunAway(back := false) {
    global RunOn, AutoWalk, KeepWalk, AttackLook, AttackLookAt, AttackPic, ClipRun, ClipPics, ClipNear, recordingtype, RunHeld

    kept := AttackPic != "", popped := false, popAt := 0, pops := 0
    ModeIsOn("")
    first := kept ? "" : IsObject(AttackLook) and A_TickCount - AttackLookAt < 10000 ? AttackLook : WH_Look() ; the moment he was hit
    If (IsObject(first))
        AttackLook := ""
    ground := false, clear := 0, looks := 0, dark := 0, was := "", hp := "", low := 100, begin := A_TickCount
    hurt := A_TickCount, mode := "", rest := false, check := 0, stam := "", shot := "", shotAt := 0

    ; the arrow keys turn the camera about 120 degrees per second (from the Roblox scripts, not measured). He does not wait for it:
    ; he runs sideways with the keys at once (RunHead) and the camera follows. way = "" straight on, "side" tries a side, "turn" the camera follows
    ClipStart()
    turn := RunTurn(), side := turn, way := "turn", goal := back ? 135 : 60, hard := false, turnAt := A_TickCount, tried := 0, shots := [], pastAt := 0, slow := 0, stuck := 0, walls := 0, dashAt := 0, dashes := 0, starts := 0, jumpAt := A_TickCount, pic := "", past := [], same := 0, traps := 0
    spots := [], usual := "", usualAt := 0, lowAt := 0, frontAt := 0, comboAt := begin, savedAt := 0
    HeldHere("")

    Loop
    {
        If (!HUD_Front() and HUD_Window() and A_TickCount - frontAt > 1000) { ; another window was clicked, no key works then
            WinActivate, % "ahk_id " HUD_Window()
            frontAt := A_TickCount, mode := ""
        }

        step := A_TickCount, f := HUD_Fight(pops ? step - popAt < 7000 : hp != "" and hp <= 50), now := A_TickCount ; looking for the icon takes 15 ms
        If (f.tag != 1 and InCombat()) ; the small window has its own picture for it
            f.tag := 1

        If (f.tag = "") { ; a hard hit makes it dark for a moment. Longer: he respawns, or the game is gone
            dark := dark ? dark : now
            If (now - dark > 10000)
                Break
            If (now - dark > 1500 and (mode != "" or turn != ""))
                RunRelease(), mode := "", turn := "", way := "", shots := []
            Sleep, 100
            Continue
        }

        dark := 0, ClipStep() ; pictures and names while he runs, also on the ground
        If (f.tag = 0 or ground or (now - hurt > 3000 and way = "" and now - savedAt > 1000)) ; nobody hits him: time to save one
            ClipSave(), savedAt := now

        If (!kept and now - begin >= 400) { ; saving the first picture takes a moment, he runs already
            kept := true
            If (recordingtype = "Screenshot" or WH_On())
                AttackPic := WH_File(first)
            Else
                HUD_Free(first)
            first := ""
            If (AttackPic != "" and recordingtype = "Screenshot" and IsObject(ClipRun))
                ClipPics.InsertAt(1, AttackPic), ClipNear++
        }

        If (f.tag = 0) {
            clear := clear ? clear : now, looks++
            If (now - clear >= 2000 and looks >= 6)
                Break
        } else {
            clear := 0, looks := 0, ground := f.down or (f.hp != "" and f.hp <= (ground ? 5 : 2)) ; he gets up with about 15
        }

        If (ground) { ; knocked or gripped, or he has just respawned
            If (mode != "" or turn != "")
                RunRelease(), mode := "", turn := "", way := "", shots := []
            If (was != "ground")
                Notify("On the ground, waiting"), AU_Log("on the ground after " Round((now - begin) / 1000) " s, lowest stamina " Round(low)), was := "ground"
            hp := "", hurt := now, comboAt := now
            Sleep, 200
            Continue
        }

        If (was != "run")
            Notify("Running away"), AU_Log("running away, HP " Round(f.hp) ", stamina " Round(f.stam)), was := "run"
        If (hp != "" and f.hp != "" and f.hp < hp - 0.7) {
            comboAt := now - hurt > 2500 ? now : comboAt, hurt := now
        }
        If (f.hp != "")
            hp := f.hp

        ; Low HP: T for the mode, again and again, while he is stunned it does nothing (owner). While it is on, T would turn it off.
        ; It only comes on when the purple bar is full, every hit he takes fills it (owner). Full is read as 95 to 99
        on := ModeIsOn(f, now, pops)
        If (on != popped)
            popped := on, AU_Log(on ? "the mode is on after T " pops " times, purple " f.purple : "the mode is off, purple " f.purple)
        If (!on and pops < 30 and f.tag = 1 and f.hp != "" and f.hp <= 40 and (f.purple = "" or f.purple >= 94) and now - popAt >= 500) {
            If (!pops)
                Notify("Low HP, pressing T")
            SendInput, % sw("t", "down")
            Sleep, 50
            SendInput, % sw("t", "up")
            pops++, popAt := A_TickCount
            If (Mod(pops, 10) = 1)
                AU_Log("pressed T " pops " times, HP " Round(f.hp))
        }
        If (f.stam != "") { ; never down to 0: walk at 15 % and sprint again at 35
            low := Min(low, f.stam), rest := f.stam <= 15 ? true : f.stam >= 35 ? false : rest
        }

        ; Hit again and again for 2 seconds and still in the same spot: a corner (recording: 14 s in one), so he turns around and runs out
        ; the other way. When he gets away while he is hit he goes on, turning around brought him back into the dojo (recording)
        If (way = "turn" or now - hurt > 2500)
            HeldHere("")
        Else If (HeldHere(now) and f.tag = 1 and now - hurt < 500 and now - comboAt >= 2000) {
            side := side = "left" ? "right" : "left", way := "turn", goal := 150, hard := true
            turn := RunTurn(side), turnAt := now, comboAt := now + 1200, shots := [], RunHead(150, side)
        }
        If (way = "turn") { ; he keeps his direction while the camera turns there
            left := goal - (now - turnAt) * 0.12

            If (left <= 10) {
                SendInput, % sw(turn, "up")
                turn := "", way := "", shots := [], RunHead(0, side) ; turning changes the picture too, so start looking again
                hard := false, mode := "" ; S ends the sprint (recording), so start it again at once
            } Else
                RunHead(hard ? left : Min(left, 90), side)
        }

        If (f.tag = 1 and !rest and now - hurt < 500 and now - dashAt > 350) { ; in a combo: dash, and right back to sprinting.
            RunDash() ; W is never let go for long: the first keys after the stun have to work
            mode := "", shots := [], dashAt := A_TickCount, dashes++, RunHead("again")
        }

        want := rest ? "walk" : "sprint"

        If (hard) { ; backwards out of a dead end, W is up
            mode := "back"
        } else If (mode != want) {
            SendInput, % sw("w", "up")

            If (want = "sprint") { ; the times the owner needs by hand, one very short tap did not always work
                Sleep, 40
                SendInput, % sw("w", "down")
                Sleep, 55
                SendInput, % sw("w", "up")
                Sleep, 55
            }

            SendInput, % sw("w", "down")
            RunOn := true, mode := want, check := A_TickCount, stam := "", starts++
        } else If (way != "" and now - hurt >= 1800) { ; not while he turns: it starts again after the turn, and two starts within about 1.4 s end the sprint (live log)
            stam := "", check := now
        } else If (want = "sprint" and stam = "") { ; the first moment does not count: after resting the bar still goes up, and a full one only goes down after 1.2 s (recording)
            If (now - check >= (f.stam >= 99 and now - hurt >= 1800 ? 1300 : 350))
                stam := f.stam, check := now
        } else If (want = "sprint" and now - check >= (now - hurt < 1800 ? 300 : stam >= 99.5 ? 2200 : 900)) { ; sprinting costs stamina. It does not go down: the stun swallowed the keys. A full bar took up to 2.5 s until it went down (live), looking earlier ended a good sprint
            If (f.stam != "" and stam != "" and f.stam > stam - (now - hurt < 1800 or stam >= 99.5 ? 0.25 : 0.5)) ; right after a hit it looks more often
                mode := "again"
            check := now, stam := f.stam
        }

        If (way = "")
            RunHead(0, side)

        ; Stuck? Also at invisible walls. In 0.3 s running changes 23 % or more of the picture, standing still 0 to 1 % (recording). In between = sliding slowly along a wall.
        ; Looks all the time and compares with 0.3 s ago, 0.2 s is enough when nothing moves at all. Not right after a hit, he can not move then
        If (now - hurt < 500 or way = "turn") {
            shots := [], spots := [], lowAt := 0
        } else If (!shots.Length() or now - shots[shots.Length()].t >= 50) {
            shot := AU_Shot()
            If (IsObject(shot))
                shots.Push({t: A_TickCount, g: shot})
            While (shots.Length() > 2 and shots[shots.Length()].t - shots[2].t >= 300)
                shots.RemoveAt(1)

            last := shots[shots.Length()], pic := shots.Length() > 1 and last.t - shots[1].t >= 300 ? AU_Moved(shots[1].g, last.g) : ""
            If (pic = "")
                For _, one in shots
                    If (last.t - one.t >= 180 and (part := AU_Moved(one.g, last.g)) <= 4)
                        pic := part

            ; At a wall he jumps, so the picture never stands still (18 to 60 %, dojo recording) and he stood there for up to 2 seconds. But it
            ; comes back to what it was up to 1.4 s ago. Only where running changes a lot (usual): on a bridge or at the sea it looks the same for long
            wall := false
            If (way = "" and pic != "") {
                part := Exp((usualAt - last.t) / 2500), usual := usual = "" ? pic : usual * part + pic * (1 - part), usualAt := last.t

                If (!spots.Length() or last.t - spots[spots.Length()].t >= 100) {
                    While (spots.Length() and last.t - spots[1].t > 1400)
                        spots.RemoveAt(1)
                    back2 := 999
                    For _, one in spots
                        If (last.t - one.t >= 330)
                            back2 := Min(back2, AU_Moved(one.g, last.g))

                    If (back2 <= 30 and usual >= 45) ; 24 was up to 3.6 s later, 30 has no new false one in 5 recorded fights
                        wall := lowAt ? true : false, lowAt := lowAt ? lowAt : last.t
                    Else
                        lowAt := 0
                    spots.Push(last)
                }
            }

            If (pic != "")
                slow := pic > 20 ? 0 : slow ? slow : now
            If (pic != "" and (pic <= 12 or wall or (slow and now - slow > 500))) { ; or creeping along a wall for half a second
                slow := 0, spots := [], lowAt := 0
                shots := [], stuck++

                If (way = "") { ; a wall: sideways at once. The first 4 walls on the same side, that finds the door of one room the fastest. After that a bit of chance, or he runs in circles where there are more rooms
                    RunJump(), jumpAt := A_TickCount
                    Random, any, 1, 100
                    If (walls >= 4 and any <= 20)
                        side := side = "left" ? "right" : "left"
                    way := "side", tried := 1, walls++, RunHead(90, side)
                } else If (tried = 1) { ; that side is blocked too
                    tried := 2, side := side = "left" ? "right" : "left", RunHead(90, side)
                } else { ; a dead end: back, the camera turns around
                    way := "turn", goal := 180, hard := true, turn := RunTurn(side), turnAt := A_TickCount, RunHead(180, side)
                }
            } else If (pic != "" and way = "side") { ; free, now the camera follows
                Random, goal, % walls <= 4 ? 90 : 60, % walls <= 4 ? 90 : 150
                way := "turn", turn := RunTurn(side), turnAt := A_TickCount, shots := []
            } else If (pic != "") {
                stuck := 0
            }

            ; Trapped (under the bridge the camera shakes, in the dojo others move): the picture changes, but it looks like
            ; 1.5 to 4 seconds ago. While running at least 20 % is different, mostly 40 to 90 % (recording)
            If (IsObject(shot) and way = "" and last.t - pastAt >= 300) {
                low2 := 999, pastAt := last.t
                While (past.Length() and pastAt - past[1].t > 4000)
                    past.RemoveAt(1)
                For _, one in past
                    If (pastAt - one.t >= 1500)
                        low2 := Min(low2, AU_Moved(one.g, shot))
                same := low2 <= 20 ? same + 1 : 0, past.Push({t: pastAt, g: shot})
            }
            If (same >= 3) {
                traps++, AU_Log("trapped, trying another way (" traps ")")
                RunRelease(), turn := RunTurn(side)
                RunBack(traps)
                SendInput, % sw(turn, "up")
                turn := "", way := "", mode := "", shots := [], past := [], same := 0, stuck := 0
            }
        }

        If (want = "sprint" and A_TickCount - jumpAt > 1300) ; over small things in the way
            RunJump(), jumpAt := A_TickCount
        RunTrace(f, mode (way = "" ? "" : " " way " " RunHeld), turn, stuck, pic, dashes, starts), pic := ""
        Sleep, % Max(10, 100 - (A_TickCount - step)) ; 10 steps a second, he sees walls later when it is slower
    }

    HUD_Free(first)
    ClipEnd()

    If (AutoWalk and !ground and mode != "") { ; keeps running until the new server loads
        SendInput, % sw("left", "up")sw("right", "up")sw("a", "up")sw("d", "up")sw("s", "up")
        RunHeld := "", KeepWalk := mode = "walk"
        SetTimer, KeepRunning, 300
    } Else
        RunRelease()
    AU_Log("the fight is over after " Round((A_TickCount - begin) / 1000) " s: " (ground ? "gripped" : "gone") ", lowest stamina " Round(low) ", stuck " walls ", trapped " traps ", dashes " dashes ", sprint started " starts)
    RunTrace("", "", "", "", "", "", "")
    Return ground ? "gripped" : "gone"
}

; ------------------------------------------------------------
; Running on while the server changes
; ------------------------------------------------------------

; Running on while the macro clicks in the server list. Only walls and stamina, the mouse is needed there
KeepRunning:
    KeepRun()
Return

KeepRun() {
    global RunOn, KeepWalk
    static shot := "", turn := "", turnEnd := 0

    If (!RunOn or !HUD_Front()) {
        RunRelease(), shot := "", turn := ""
        Return
    }

    If (turn != "") {
        If (A_TickCount >= turnEnd) {
            SendInput, % sw(turn, "up")sw("a", "up")sw("d", "up")sw("s", "up")
            turn := "", shot := ""
        }

        Return
    }

    stam := HUD_Read().stam
    If (!KeepWalk and stam != "" and stam <= 15) {
        SendInput, % sw("w", "up")sw("w", "down")
        KeepWalk := true
    }

    now := AU_Shot()
    If (IsObject(shot) and IsObject(now) and AU_Moved(shot, now) <= 12) {
        turn := RunTurn(), turnEnd := A_TickCount + 750
        SendInput, % sw("s", "down")sw(turn = "left" ? "a" : "d", "down") ; sideways, W stays down
    }

    shot := now
}

; ------------------------------------------------------------
; Keys
; ------------------------------------------------------------

RunRelease() {
    global RunOn, RunHeld
    RunHeld := ""
    SetTimer, KeepRunning, Off
    SendInput, % sw("w", "up")sw("s", "up")sw("left", "up")sw("right", "up")sw("a", "up")sw("d", "up")
    RunOn := false
}

; Turns the camera while he runs, RunAway lets go of the key again
RunTurn(key := "") {
    Random, any, 0, 1
    key := key != "" ? key : any ? "left" : "right"
    SendInput, % sw(key, "down")
    Return key
}

; Runs this many degrees to a side of where the camera looks. W stays down up to 90, S takes away the forward part (like running in
; place). The sprint ends with it (recording), RunAway starts it again. More than that only goes without W. "again" = the dash let go of the keys
RunHead(angle, side := "") {
    global RunHeld
    static last := 0, to := ""
    If (angle = "again")
        RunHeld := "", angle := last, side := to
    last := angle, to := side, key := side = "left" ? "a" : "d"
    want := angle < 22 ? "" : angle < 67 ? key : angle < 157 ? "s" key : "s", noW := angle >= 112

    If (want noW = RunHeld)
        Return
    SendInput, % (InStr(want, "s") ? "" : sw("s", "up"))(InStr(want, "a") ? "" : sw("a", "up"))(InStr(want, "d") ? "" : sw("d", "up"))
    If (noW)
        SendInput, % sw("w", "up")
    Loop, Parse, want
        SendInput, % sw(A_LoopField, "down")
    RunHeld := want noW
}

; Out of a place where W does not help: backwards or sideways, with jump held (that also swims up)
RunBack(try) {
    key := ["s", "a", "d"][Mod(try - 1, 3) + 1]
    SendInput, % sw(key, "down")sw("Space", "down")
    Sleep, 1200
    SendInput, % sw(key, "up")sw("Space", "up")
}

RunJump() {
    SendInput, % sw("Space", "down")
    Sleep, 60
    SendInput, % sw("Space", "up")
}

; Jump and dash to the back or to a side
RunDash() {
    Random, i, 1, 3
    key := ["s", "a", "d"][i]
    SendInput, % sw("Space", "down")sw(key, "down")
    Sleep, 50
    SendInput, % sw("q")
    Sleep, 50
    SendInput, % sw(key, "up")sw("Space", "up")
}

; Is he still where he was 1.2 to 2.5 seconds ago? In a corner 24 to 48 % of the picture is different while he is hit, 61 % or more when he
; gets away (15 combos in 3 recordings). Looks every 0.2 s. Without now = start again
HeldHere(now) {
    static past := [], held := false
    If (now = "") {
        past := [], held := false
        Return false
    }
    If (past.Length() and now - past[past.Length()].t < 200)
        Return held

    shot := AU_Shot()
    If (!IsObject(shot))
        Return held
    While (past.Length() and now - past[1].t > 2500)
        past.RemoveAt(1)

    least := 999
    For _, one in past
        If (now - one.t >= 1200)
            least := Min(least, AU_Moved(one.g, shot))
    past.Push({t: now, g: shot}), held := least <= 50
    Return held
}

; Is the mode on? A blue icon shows up 0.4 s after the right T and stays for 5 s, after it the purple bar goes down, 1.2 % a second.
; Off = the bar stands still or fills up. The icon is also there after joining a server, so it only counts when it came after a T.
; Without f = a new fight
ModeIsOn(f, now := 0, pops := 0) {
    static past := [], iconAt := 0, fallAt := 0, lower := 0, old := false
    If (!IsObject(f)) {
        past := [], iconAt := 0, fallAt := 0, lower := 0, old := false
        Return
    }

    If (!f.popping)
        old := false
    Else If (!pops)
        old := true
    If (f.popping and !old)
        iconAt := now

    If (f.purple != "") {
        While (past.Length() and now - past[1].t > 3000)
            past.RemoveAt(1)
        top := f.purple
        For _, one in past
            top := Max(top, one.p)
        lower := f.purple <= top - 1.5 ? (lower ? lower : now) : 0
        If (lower and now - lower >= 500) ; a hard hit paints the screen red for a moment
            fallAt := now
        past.Push({t: now, p: f.purple})
    }
    Return (iconAt and now - iconAt < 3500) or (fallAt and now - fallAt < 4000) ? true : false
}

; Every step of running away, only with DevMode=1. Without f = the end
RunTrace(f, mode, turn, stuck, pic, dashes, starts) {
    global DevMode
    static text := "", saved := 0
    If (DevMode != 1)
        Return
    If (IsObject(f))
        text .= A_Hour ":" A_Min ":" A_Sec "." A_MSec " tag " f.tag " hp " Round(f.hp, 1) " stam " Round(f.stam, 1) " purple " f.purple " " mode (turn ? " turns " turn : "") (stuck ? " stuck " stuck : "") (pic != "" ? " picture " pic : "") " d" dashes " s" starts "`n"
    If (!IsObject(f) or A_TickCount - saved > 1000) {
        FileAppend, % text (IsObject(f) ? "" : "END`n"), %LogDir%\run-away.txt
        text := "", saved := A_TickCount
    }
}
