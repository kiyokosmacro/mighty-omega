; ============================================================
; macro/combat/clip.ahk
; Clip Username: pictures or a video of who attacks you, while he runs away.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; While he runs
; ------------------------------------------------------------

; Clip Username while he runs away (RunAway calls these three): nothing here waits, so he never stops for it.
; Zooms out, takes pictures in the first seconds while the attacker is close, and goes over the player list one name at a time
ClipStart() {
    global ClipRun, ClipPics, ClipNear, ClipSaid, AttackPic, recordingtype
    ClipRun := "", ClipPics := [], ClipNear := 0, ClipSaid := ""
    If (recordingtype != "Video" and recordingtype != "Screenshot")
        Return

    If (recordingtype = "Screenshot") {
        If (AttackPic != "") ; else RunAway takes it when he runs already
            ClipPics.Push(AttackPic), ClipNear := 1
    }

    OnExit("ClipExit")
    ClipPress("start")
    SendInput, % sw("o", "down") ; zoom out, so everybody near him is on the picture
    ClipRun := {begin: A_TickCount, zoom: true, taken: 1, step: HUD_ShiftLock(false) ? "look" : "done", next: A_TickCount + 200, opened: false, rows: [], i: 0, over: false, pages: 0, shown: 0, video: recordingtype = "Video"}
}

ClipStep() {
    global ClipRun, ClipPics, ClipNear

    c := ClipRun, now := A_TickCount
    If (!IsObject(c))
        Return
    If (c.zoom and now - c.begin >= 1500) {
        SendInput, % sw("o", "up")
        c.zoom := false
    }

    If (!c.video and !c.stopped and c.taken < 4 and now - c.begin >= [1000, 2500, 4500][c.taken]) {
        c.taken++, one := WH_Look()
        If (IsObject(one))
            ClipPics.InsertAt(++ClipNear, one) ; before the names
        Return
    }

    If (c.video and now - c.begin >= 15000 and c.step = "done")
        ClipPress("stop"), c.video := false, c.stopped := true
    If (c.step = "done" or now < c.next or !HUD_Front())
        Return
    If (now - c.begin > 45000) {
        ClipListDone(c)
        Return
    }

    Switch c.step {
        case "look": {
            list := HUD_Players(true)

            If (list and !list.rows.Length()) { ; open, but scrolled past the last name: Tab would close it
                If (c.up) {
                    ClipListDone(c)
                    Return
                }

                HUD_HoverPlayer(150)
                SendInput, % sw("WheelUp", "20")
                c.up := true, c.next := A_TickCount + 400
            } else If (list) {
                HUD_HoverPlayer(list.rows[1])
                SendInput, % sw("WheelUp", "20")
                c.step := "page", c.next := A_TickCount + 300
            } else If (!c.opened) {
                SendInput, % sw("Tab")
                c.opened := true, c.next := A_TickCount + 700
            } else {
                ClipListDone(c)
            }
        }

        case "page": {
            list := IsObject(c.list) ? c.list : HUD_Players(), c.list := "" ; one look takes 0.1 s, the one after the scrolling is good for both
            If (!list or ++c.pages > 12) {
                ClipListDone(c)
                Return
            }

            c.rows := list.rows, c.i := 1, c.over := false, c.step := "name"
            If (c.lines and (moved := ClipScrolled(c.lines, list.lines, c.last - 46))) ; the names from before the scrolling do not need a second look
                While (c.i < c.rows.Length() and c.rows[c.i] < c.last - moved + 18)
                    c.i++
        }

        case "name": {
            If (!c.over) {
                HUD_HoverPlayer(c.rows[c.i])
                c.over := true, c.next := A_TickCount + 220 ; the full username needs a moment
                Return
            }

            c.over := false, c.shown++

            If (!c.video and !c.stopped) {
                one := WH_Look()
                If (IsObject(one)) {
                    ClipPics.Push(one)
                    If (ClipPics.Length() * one.w * one.h * 4 > 400000000) ; a big screen: not too much memory
                        ClipSave()
                }
            }

            If (++c.i <= c.rows.Length())
                Return

            c.lines := HUD_Players().lines, c.last := c.rows[c.rows.Length()]
            SendInput, % sw("WheelDown", "2")
            c.step := "moved", c.next := A_TickCount + 350
        }

        case "moved": {
            after := HUD_Players()
            If (!after or !IsObject(c.lines) or HUD_SameLines(c.lines, after.lines)) ; it did not move, so this was the end
                ClipListDone(c)
            Else
                c.step := "page", c.list := after
        }
    }
}

; How many pixels the names went up, 0 = can not tell. The first lines are the title, that one stays
ClipScrolled(a, b, end) { ; end = the line of the last name that was there before
    best := 1, by := 0

    Loop, 440
    {
        d := A_Index + 19, diff := 0, all := 0, i := 80
        While (i + d <= end) {
            diff += Abs(a[i + d] - b[i]), all += Max(a[i + d], b[i]), i += 3
        }

        If (all > 60 and diff / all < best)
            best := diff / all, by := d
    }

    Return best < 0.3 ? by : 0
}

ClipListDone(c) {
    If (c.shown and HUD_Front()) { ; back to the top, or it is empty at the next attack
        HUD_HoverPlayer(150)
        SendInput, % sw("WheelUp", "20")
    }

    If (c.opened) { ; it was closed before
        SendInput, % sw("Tab")
    }
    c.step := "done", c.opened := false
    Notify("Players shown: " c.shown)
}

ClipEnd() {
    global ClipRun, ClipPics, ClipSaid
    c := ClipRun, ClipRun := ""
    If (!IsObject(c))
        Return

    SendInput, % sw("o", "up")
    If (c.step != "done")
        ClipListDone(c)
    If (c.video)
        ClipPress("stop")
    ClipSave(true)
    ClipSaid := ClipWhere(WH_Proof(ClipPics)) ; before Discord gets them, they are deleted after that
    If (ClipSaid != "")
        Notify(ClipSaid)
}

; The pictures of a fight wait in the memory: making a file takes 0.15 s, and he reacts too late to walls then.
; Saves the first one that waits, all = every one of them
ClipSave(all := false) {
    global ClipPics, ClipNear
    i := 1
    While (IsObject(ClipPics) and i <= ClipPics.Length()) {
        If (!IsObject(ClipPics[i])) {
            i++
            Continue
        }

        one := WH_File(ClipPics[i])
        If (one != "") {
            ClipPics[i] := one
        } Else {
            ClipPics.RemoveAt(i)
            If (i <= ClipNear)
                ClipNear--
        }
        If (!all)
            Return
    }
}

; Closed in the middle of a fight: the pictures are saved anyway
ClipExit() {
    global ClipRun, ClipPics
    If (!IsObject(ClipRun))
        Return
    ClipRun := "", ClipSave(true), WH_Proof(ClipPics)
}

; The pictures of the last fight, only once
ClipTake() {
    global ClipPics
    pics := IsObject(ClipPics) ? ClipPics : [], ClipPics := []
    Return pics
}

; ------------------------------------------------------------
; Video key and folders
; ------------------------------------------------------------

; Where the clip or the pictures are. saved = how many pictures were saved. The macro only presses the key for
; a video, so it can not know if Medal or OBS really made one
ClipWhere(saved) {
    global recordingtype
    IniRead, app, %SetFile%, Recording, ClipWith, Roblox
    If (recordingtype = "Video")
        Return InStr(app, "Medal") or InStr(app, "OBS") ? "Pressed " ClipKeyOf(app) " for " app ", look there for the video." : "The video should be in Videos\Roblox."
    If (recordingtype = "Screenshot")
        Return saved ? "Pictures saved in Pictures\Kiyoko's Macro." : "The pictures could not be saved."
}

; Says it once at the start too
ClipNote() {
    global recordingtype
    IniRead, app, %SetFile%, Recording, ClipWith, Roblox
    If (recordingtype = "Video")
        Notify("If you get attacked, the video is in " (InStr(app, "Medal") or InStr(app, "OBS") ? app " (" ClipKeyOf(app) ")" : "Videos\Roblox"))
    else If (recordingtype = "Screenshot")
        Notify("If you get attacked, the pictures are in Pictures\Kiyoko's Macro")
}

ClipKeyOf(app) {
    If InStr(app, "OBS")
        IniRead, key, %SetFile%, Recording, KeyOBS, F7
    else If InStr(app, "Medal")
        IniRead, key, %SetFile%, Recording, KeyMedal, F8
    else
        key := "F12"
    Return key
}

; Roblox and OBS record from "start" to "stop" with the same key, so "stop" is only pressed when "start" really was (ClipOn), or it would
; start a new one. Medal and ShadowPlay save what already happened, so their key is only pressed at the end
ClipPress(when) {
    global recordingtype, ClipOn
    If (recordingtype != "Video")
        Return

    IniRead, app, %SetFile%, Recording, ClipWith, Roblox
    medal := InStr(app, "Medal"), key := ClipKeyOf(app)

    If (when = "start") {
        If (medal or !HUD_Front())
            Return
        ClipOn := {key: key, obs: InStr(app, "OBS") > 0}
    } Else If (!medal) {
        If (!IsObject(ClipOn))
            Return
        key := ClipOn.key, obs := ClipOn.obs, ClipOn := ""

        If (!HUD_Front()) {
            If (obs) { ; Roblox is closed or behind something: OBS hears its key everywhere, and it must not record for hours
                code := "{sc" Format("{:x}", GetKeySC(key)) " "
                SendInput, % code "down}"
                Sleep, 80
                SendInput, % code "up}"
                Notify("Save clip " key)
                Return
            }

            game := HUD_Window()
            If (!game)
                Return
            WinActivate, ahk_id %game%
            Sleep, 150
        }
    }

    Notify((when = "start" ? "Start clip " : "Save clip ") key)
    SendInput, % sw(key, "down")
    Sleep, 80
    SendInput, % sw(key, "up")
}
