; ============================================================
; cook/cooking/loop.ahk
; Cooks the food you picked again and again, until an ingredient is gone.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; Start and end
; ------------------------------------------------------------

CookClick:
    CookStart(Recipes[RegExReplace(A_GuiControl, "\D")])
Return

CookStart(r) {
    If (Cooking != "")
        Return

    If (!HUD_Window()) {
        MsgBox, 262192, Kiyoko's AutoCook, Roblox is not open.
        Return
    }

    If (OthersTrain()) {
        MsgBox, 262192, Kiyoko's AutoCook, Kiyoko's Mighty Omega Macro is training right now. Both need your mouse, so stop that one first.
        Return
    }

    Gui, 1:Hide
    TrainingMark(true), Cooking := r.name ; the macro does not start now, PvP pauses
    why := CookLoop(r)
    KeyK(false)
    KWait := true, Cooking := "", TrainingMark(false)

    If (why != "") {
        Notify(why)
        MsgBox, 262192, Kiyoko's AutoCook, %why%
    }

    Gui, 1:Show
}

; ------------------------------------------------------------
; The loop
; ------------------------------------------------------------

; Returns why it stopped, "" = Cancel
CookLoop(r) {
    pan := CookPan()
    If (!pan)
        Return ""
    Notify("Cooking " r.name)
    done := 0

    Loop {
        If (!CookFront())
            Return "Roblox was closed."
        why := CookSlots(r)
        If (why = "")
            why := CookOne(r, pan)
        If (why != "")
            Return why (done ? "`n`nCooked " done " times." : "")
        Notify("Cooked " (++done) " times")
    }
}

; Where is the pan? The mouse shows it. Nothing is saved, he never stands at the same place twice
CookPan() {
    ask := "Stand in front of the pan and put your mouse on it, then press K."

    Loop {
        KeyK(false) ; K does nothing while the box is open
        MsgBox, 262209, Kiyoko's AutoCook, %ask%
        IfMsgBox, Cancel
            Return ""
        KeyK(true)
        Notify("Press on K to start")
        WinActivate, ahk_exe RobloxPlayerBeta.exe

        KWait := true
        Pause
        KWait := false

        WinActivate, ahk_exe RobloxPlayerBeta.exe
        Sleep, 300
        VarSetCapacity(pt, 8, 0), DllCall("GetCursorPos", "Ptr", &pt), c := HUD_Client(HUD_Window())
        x := NumGet(pt, 0, "Int") - c.x, y := NumGet(pt, 4, "Int") - c.y
        If (x >= 0 and y >= 0 and x < c.w and y < c.h)
            Return {x: x, y: y}
        ask := "Your mouse was not in Roblox. Put it on the pan, then press K."
    }
}

; Nothing is pressed while another window is in front. false = Roblox is closed
CookFront() {
    If (!HUD_Front())
        Notify("Waiting until Roblox is in front")
    While (!HUD_Front()) {
        If (!HUD_Window())
            Return false
        Sleep, 300
    }
    Return true
}

; ------------------------------------------------------------
; One time
; ------------------------------------------------------------

; Click on the pan, everything in, click again, wait. "" = fine, else why it has to stop
CookOne(r, pan) {
    HUD_Click(pan.x, pan.y)
    Sleep, 300

    For i, need in r.needs {
        why := CookAdd(r, i, need[1], need[2])
        If (why != "")
            Return why
    }

    INV_PutAway(3000)
    HUD_Click(pan.x, pan.y)

    ready := A_TickCount + (Aptitude = 1 ? r.fast : r.wait) * 1000
    While (A_TickCount < ready) {
        Notify("Done in " Ceil((ready - A_TickCount) / 1000) " s")
        Sleep, 250
    }
    Return ""
}

; Takes it in the hand and presses E, once for every piece
CookAdd(r, i, name, amount) {
    fails := 0

    While (amount > 0) {
        If (!CookFront())
            Return "Roblox was closed."

        If (INV_Equip(i) != 1) { ; the last piece is gone: get more from the bag
            If (++fails > 3)
                Return "Could not take " name " in the hand."
            Sleep, 200
            why := CookSlots(r)
            If (why != "")
                Return why
            Continue
        }

        SendInput, % sw("e", "down")
        Sleep, 40
        SendInput, % sw("e", "up")
        amount--
        Sleep, 280
    }
    Return ""
}
