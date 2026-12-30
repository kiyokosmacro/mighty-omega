; ============================================================
; macro/trainings/strike-speed/hand.ahk
; Changes between the style and the item.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

SSStyle() {
    Loop, 3
    {
        If (INV_Equip(1) = 1)
            Return true
        Sleep, 200
    }
    Return false
}

; Puts the style away right after a round
SSDropStyle() {
    If (INV_Held() = 1)
        Sendinput, % sw(1)
}

; Waits until the hand is empty, without pressing anything. false = not sure, then INV_PutAway does it
SSHandEmpty() {
    begin := A_TickCount
    Loop {
        If (INV_Held() = 0)
            Return true
        Sleep, 30
    } Until (A_TickCount - begin > 900)
    Return false
}

; Is Strike Speed in a slot? "" when the hotbar can not be read (the style on slot 1 is always there)
SSHasItem() {
    v := INV_Look()
    If (!IsObject(v) or !v.slots[1].item)
        Return ""
    For i, box in v.slots
        If (box.drink = "Strike Speed")
            Return i
    Return 0
}
