; ============================================================
; macro/core/choices.ahk
; Loads what was picked last time into all the pages.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

LoadChoices:
    Notify("Loaded UI")
    HideOthers("Home")
    OpenTab := "Home"
    IniRead, Treadmill, %SetFile%, Data, Treadmill
    IniRead, Weight, %SetFile%, Data, Weight
    IniRead, StrikePower, %SetFile%, Data, StrikePower
    IniRead, StrikeSpeed, %SetFile%, Data, StrikeSpeed
    IniRead, Durability, %SetFile%, Data, Durability
    IniRead, Muscle, %SetFile%, Data, Muscle
    IniRead, AutoRun, %SetFile%, Data, AutoRun
    IniRead, AutoSaved, %SetFile%, Data, Auto
    AutoSaved := StrReplace(AutoSaved, ",Stop,", ",Exit Roblox,") ; its name before

    for Item, Value in {"au": AutoSaved, "mu": Muscle, "ru": AutoRun, "T": Treadmill, "W": Weight, "SP": Strikepower, "SS": StrikeSpeed, "d": Durability} {
        If (Value != "ERROR") {
            Loop, Parse, Value, `,
            {
                v := Item (A_Index * 2)
                If (A_LoopField = "")
                    continue
                If (v = "SP6" or v = "d4" or v = "SS4" or v = "T8" or v = "W6" or v = "mu8")
                    GuiControl,, %v%, % A_LoopField >= 100 ? 99 : RegExReplace(A_LoopField, "(\.\d\d)\d+$", "$1") ; never 15.200000
                else If (v = "au20")
                    GuiControl,, au20, % A_LoopField = "Yes"
                else
                    GuiControl, ChooseString, %v%, %A_LoopField%
                If (v = "mu2")
                    Gosub, MuscleGoal ; the speed list has to fit before its choice is loaded
            }
        }
    }

    NumberBoxes := {T8: TreadFatigueHwnd, W6: WeightFatigueHwnd, mu8: MuscleFatigueHwnd, SP6: SPFatigueHwnd, d4: DuraFatigueHwnd, SS4: SSFatigueHwnd, dv3: EatAtHwnd, dv8: ShortHwnd}, NumberSteps := {}

    for ctrl, hwnd in NumberBoxes
        If (hwnd) {
            GuiControlGet, now,, %ctrl%
            NumberSteps[ctrl] := {list: [now ""], at: 1} ; undo goes back to the loaded value
        }
    OnMessage(0x102, "NumberKey")

    Notify("Loaded Settings")
Return

; ------------------------------------------------------------
; Eating
; ------------------------------------------------------------

; Hunger % to eat at. Only the dev page of the owner can change it
EatAtNumber() {
    Return IsFunc("DEV_EatAt") ? Func("DEV_EatAt").Call() : 20
}
