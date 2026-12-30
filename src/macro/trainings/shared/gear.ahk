; ============================================================
; macro/trainings/shared/gear.ahk
; The question about the light vest and the limb weights, and putting the weights on.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; Asks about the light vest or the limb weights: "on" = put it on, "already" and "none" = touch nothing.
; Closing the box counts as none. Looking at the character was wrong too often (hair, clothes, light)
AskGear(question, none) {
    global GearNone := none
    SetTimer, GearButtons, 10
    MsgBox, 262179, Kiyoko's Mighty Omega Macro, %question%
    SetTimer, GearButtons, Off
    IfMsgBox, Yes
        Return "on"
    IfMsgBox, No
        Return "already"
    Return "none"
}

; Gives the three buttons of that box their names
GearButtons() {
    global GearNone
    hwnd := WinExist("Kiyoko's Mighty Omega Macro ahk_class #32770 ahk_pid " DllCall("GetCurrentProcessId"))
    If (!hwnd)
        Return
    ControlSetText, Button1, Put it on, ahk_id %hwnd%
    ControlSetText, Button2, Already on, ahk_id %hwnd%
    ControlSetText, Button3, %GearNone%, ahk_id %hwnd%
    ControlGetText, now, Button3, ahk_id %hwnd%
    If (now = GearNone)
        SetTimer, GearButtons, Off
}

LimbWeights() {  ; the slot setup after it puts them back in the bag
    Notify("Putting limb weights on")
    Switch INV_UseOnce("Limb Weights", false) {
        case "on"     : Notify("Limb weights are on")
        case "unsure" : Notify("Can not see your limb weights, check them")
        case "none"   : Notify("No limb weights found")
        default       : Notify("Could not use the limb weights")
    }
}
