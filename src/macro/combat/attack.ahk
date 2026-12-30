; ============================================================
; macro/combat/attack.ahk
; Somebody attacks you: notices it, runs away and stops or goes on.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; The combat tag: the red paint behind the name, in every window size.
; The moment it shows up is kept as a picture (owner: the first picture has to show who hit him), RunAway saves it
InCombat() {
    global AttackLook, AttackLookAt, recordingtype
    static red := 0

    If (HUD_InCombat() != 1)
        Return false
    If ((!red or A_TickCount - red > 3000) and (recordingtype = "Screenshot" or WH_On())) {
        HUD_Free(AttackLook)
        AttackLook := WH_Look(), AttackLookAt := A_TickCount
    }

    red := A_TickCount
    Return true
}

Tag(i = "") {
    global DuraOn, TMOn, AutoWalk, AutoBack, Tagfunc, FleeFrom, AttackPic, ClipSaid, ClipNear
    static busy := false

    If (busy or !InCombat())
        Return

    Sleep, 100 ; look twice
    If (!InCombat())
        Return

    busy := true
    SetTimer,, Off
    If (DuraOn)
        DuraStop()
    If (TMOn) ; you can not run away while on the treadmill
        TM_Leave()
    SendInput, % sw("w", "up")sw("s", "up")
    Click, Up
    Notify("Found Combat Tag")
    FleeFrom := A_TickCount, AttackPic := "" ; run first: the picture comes a moment later, the one message after the fight
    If (AutoWalk)
        AU_Log("attacked at the bag"), Func("AU_Lock").Call(true)
    HUD_ShiftLock(false)
    Fled := RunAway(true)

    If (AutoWalk) { ; SP goes back to a bag
        AttackNews(Fled)
        AutoBack := true, busy := false
        SetTimer, %Tagfunc%, 300
        Return
    }

    Pics := ClipTake()
    If (!Pics.Length() and AttackPic != "")
        Pics := [AttackPic]

    If (!WH_On()) { ; nobody gets them, the ones for the user are saved already
        For _, one in Pics
            WH_Remove(one)
        Pics := []
    }

    While (Pics.Length() > Max(1, Min(4, ClipNear))) ; 4 pictures at most, the names are only in the folder
        WH_Remove(Pics.Pop())

    Said := ClipSaid = "" ? "" : "`n" ClipSaid
    If (Fled = "gripped") { ; the attack and the grip are two messages (owner)
        WH_Event("You were attacked", "You were knocked." Said, 0xE5484D, true, Pics.Length() ? Pics : "")
        StopMacro("You were gripped and respawned.", i, "shot", "You were gripped")
    }

    StopMacro("You were attacked. The combat tag is gone now." Said, i, Pics.Length() ? Pics : "shot", "You were attacked")
}
