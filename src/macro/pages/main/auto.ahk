; ============================================================
; macro/pages/main/auto.ahk
; The Auto page: its settings, the key and the start of Auto.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

; ------------------------------------------------------------
; The page
; ------------------------------------------------------------

BuildAuto:
    ; Auto: the in-game macro walks and sleeps, our macro trains
    Gui, Margin, 80, 50
    Gui, Add, Text, ym xm            vau1           ,Training
    Gui, Add, DDL, w150 ym+20 xm     vau2 gAutoBoxes, % PLAN_Names(true)

    Gui, Add, Text, ym+45 xm         vau3           ,Rhythm
    Gui, Add, DDL, w150 ym+65 xm     vau4 gAutoSave           ,Do Nothing|Rhythm

    Gui, Add, Text, ym+90 xm         vau5           ,Eating Method
    Gui, Add, DDL, w150 ym+110 xm    vau6 gAutoSave           ,Food|Food + Scalar

    Gui, Add, Text, ym+135 xm        vau7           ,Stamina Regen Method
    Gui, Add, DDL, w150 ym+155 xm    vau8 gAutoSave           ,Super Fast|Fast|Medium|Slow

    Gui, Margin, 300, 50
    Gui, Add, Text, ym xm            vau9           ,Clip Username
    Gui, Add, DDL, w150 ym+20 xm     vau10 gAutoSave          ,Video|Screenshot|Do Nothing

    Gui, Add, Text, ym+45 xm        vau17          ,Server Region
    Gui, Add, DDL, w150 ym+65 xm     vau16 gAutoSave          ,EU|NA|ASIA

    Gui, Add, Text, ym+90 xm         vau19          ,No card or no money
    Gui, Add, DDL, w150 ym+110 xm    vau18 gAutoSave          ,Wait and ping|Exit Roblox|Shutdown|Skip to the next one
    Gui, Add, Checkbox, ym+159 xm w14 h16 vau20 gAutoBoxes
    Gui, Add, Text, ym+160 xm+18 w140 h16 vau31 gAutoCardText, Permanent Card Gamepass
    Gui, Font, Bold c0A58B8
    Gui, Add, Text, x418 y140 w16 h15 Center vau32 gPageMoney HwndMoneyHelpHwnd, ?
    Gui, Font, Norm cBlack
    Gui, Add, Text, w150 h30 ym+155 xm vau29, Needs cash on you, the card does not work here.

    Gui, Font, underline c0A58B8
    Gui, Add, Text, x163 y50 w67 Right vau30 gPagePlan HwndPlanLinkHwnd, Make a plan
    Gui, Add, Text, x80 y255         vau25 gAutoChangeKey HwndChangeKeyHwnd, Change key
    Gui, Font, norm cBlack
    Gui, Add, Checkbox, % "x172 y254 w14 h16 vau33 gRestartPick Checked" RS_On()
    Gui, Add, Text, x190 y255 w140 h16 vau34 gRestartText, Go on after a restart

    ; without a key only this is shown, in the middle of the page
    SavedKey := SEC_Read("Auto", "Key")
    Gui, Add, Text, x160 y118        vau21          ,Auto key
    Gui, Font, underline c0A58B8
    Gui, Add, Text, x300 y118 w80 Right vau22 gGetKey HwndGetKeyHwnd, Get a key
    Gui, Font, norm cBlack
    Gui, Add, Edit, x160 y138 w220 h20 vau23 -Multi Password
    Gui, Add, Button, x220 y172 w100 h23 vau24 gAutoUnlock, Unlock
    Gui, Add, Button, x280 y172 w100 h23 vau26 gAutoCancelKey, Cancel

    Gui, Add, Button, w100 h23 x356 y250 vau15 gAuto    ,Done

    ; only while the text reader is installed, in the place of Change key. 0x8 = the bar moves by itself
    Gui, Add, Text, x80 y240 w265 vau27, Installing the text reader...
    Gui, Add, Progress, x80 y258 w265 h10 0x8 vau28 HwndReaderBarHwnd
    SendMessage, 0x40A, 1, 40,, ahk_id %ReaderBarHwnd%
Return

TabAuto:
    If (OpenTab = "AU") ; it is open already
        Return
    OpenTab := "AU", AutoEdit := false, AutoCancel := false
    HoldDraw()
    GuiControl,, title, % Chr(0x1F501) " Auto Tab"
    HideOthers("Auto")
    ShowTab("Auto")
    Gosub, AutoBoxes
    DrawNow()
    Notify("Displaying Auto Tab")
Return

AutoCardText:
    GuiControlGet, HasCard,, au20
    GuiControl,, au20, % !HasCard

; Only SP is done by our macro, so only SP has all the settings. Food and the bed cost money in every training
AutoBoxes:
    AutoHeld := HoldDraw()

    ; no key yet, or another one is typed in: only the key box
    AutoLocked := AutoEdit or !LIC_KeyLooksRight(SavedKey)
    Loop, 25
        GuiControl, % (A_Index >= 21 and A_Index <= 24) = AutoLocked ? "Show" : "Hide", au%A_Index%
    GuiControl, % AutoLocked and AutoCancel ? "Show" : "Hide", au26
    GuiControl, % ReaderPid ? "Show" : "Hide", au27
    GuiControl, % ReaderPid ? "Show" : "Hide", au28
    If (ReaderPid)
        GuiControl, Hide, au25
    GuiControl, Hide, au29
    GuiControl, % AutoLocked ? "Hide" : "Show", au31
    GuiControl, % AutoLocked ? "Hide" : "Show", au30
    GuiControl, % AutoLocked ? "Hide" : "Show", au32
    GuiControl, % AutoLocked or ReaderPid ? "Hide" : "Show", au33
    GuiControl, % AutoLocked or ReaderPid ? "Hide" : "Show", au34
    If (AutoLocked) {
        GuiControl, MoveDraw, au24, % "x" (AutoCancel ? 160 : 220) ; Unlock is in the middle without Cancel
        If (AutoHeld)
            DrawNow()
        Return
    }

    GuiControlGet, AutoPick,, au2
    GuiControlGet, HasCard,, au20
    GuiControlGet, NoMoney,, au18
    PlanNow := PLAN_Load(), InPlan := AutoPick = "Custom Plan" and IsObject(PlanNow)
    GuiControl,, au30, % IsObject(PlanNow) ? "Edit plan" : "Make a plan"

    ; a plan shows the boxes of everything that is in it. Cash = treadmill and weights, they do not take the card
    IsSP := false, Cash := false, OnlyCash := true
    For _, v in InPlan ? PlanNow.lines : [{name: AutoPick}] {
        IsSP := IsSP or v.name = "Striking Power" or v.name = ""
        TakesCash := v.name = "Stamina" or v.name = "Running Speed" or v.name = "Lower Body Muscle" or v.name = "Upper Body Muscle"
        Cash := Cash or TakesCash, OnlyCash := OnlyCash and TakesCash
    }
    HasCard := HasCard and !OnlyCash and !InPlan ; it changes nothing there. It stays ticked for the others
    For _, v in ["au3", "au4", "au5", "au6", "au7", "au8"]
        GuiControl, % IsSP ? "Show" : "Hide", %v%
    GuiControl,, au18, % InPlan ? "|Skip to the next one|Wait and ping" : "|Wait and ping|Exit Roblox|Shutdown"
    If (NoMoney = "Wait and ping" or (InPlan ? NoMoney = "Skip to the next one" : NoMoney = "Exit Roblox" or NoMoney = "Shutdown")) ; else it is not in this list, and nothing is picked
        GuiControl, ChooseString, au18, %NoMoney%
    GuiControl, % HasCard ? "Hide" : "Show", au18
    GuiControl, % HasCard ? "Hide" : "Show", au19
    GuiControl, % HasCard ? "Hide" : "Show", au32

    ; SP needs the left side for its own boxes. In the others Clip Username is there, below Training
    GuiControlGet, Row, Pos, au1
    GuiControlGet, RowBox, Pos, au2
    GuiControlGet, Right, Pos, au17
    Down := IsSP ? 45 : 0
    GuiControl, MoveDraw, au9, % "x" (IsSP ? RightX : RowX) " y" RowY + 45 - Down
    GuiControl, MoveDraw, au10, % "x" (IsSP ? RightX : RowX) " y" RowBoxY + 45 - Down
    GuiControl, MoveDraw, au17, % "y" RowY + Down
    GuiControl, MoveDraw, au16, % "y" RowBoxY + Down

    GuiControl, MoveDraw, au19, % "y" RowY + Down + 45
    GuiControl, MoveDraw, au32, % "y" RowY + Down + 45
    GuiControl, MoveDraw, au18, % "y" RowBoxY + Down + 45

    ; the gamepass is below No card or no money. Ticked, that one is gone and the gamepass takes its place
    GuiControl, MoveDraw, au20, % "y" RowBoxY + Down + (HasCard ? 45 : 90) + 4
    GuiControl, MoveDraw, au31, % "y" RowBoxY + Down + (HasCard ? 45 : 90) + 5
    GuiControl, % OnlyCash ? "Hide" : "Show", au20
    GuiControl, % OnlyCash ? "Hide" : "Show", au31
    GuiControl,, au29, % OnlyCash ? "Needs cash on you, the card does not work here." : "Treadmill/weights need cash"
    GuiControl, MoveDraw, au29, % "w" (OnlyCash ? 150 : 170) " h" (OnlyCash ? 30 : 14) " y" RowBoxY + Down + (OnlyCash ? 90 : 114)
    GuiControl, % Cash ? "Show" : "Hide", au29
    If (AutoHeld) ; opened from the tab, that one draws it
        DrawNow()
    If (A_GuiControl = "au2" or A_GuiControl = "au20" or A_GuiControl = "au31")
        Gosub, AutoSave
Return

; Every change in the Auto tab is saved right away, not only with Done. Same order as CheckVars in the label Auto
AutoSave:
    AutoLine := ""
    For _, v in ["au2", "au4", "au6", "au8", "au10", "", "", "au16", "au18", "au20"] {
        now := A_Index = 6 ? 20 : "Yes"
        If (v != "")
            GuiControlGet, now,, %v%
        AutoLine .= (A_Index = 1 ? "" : ",") (v = "au20" ? (now ? "Yes" : "No") : now)
    }
    IniWrite, %AutoLine%, %SetFile%, Data, Auto
Return

; ------------------------------------------------------------
; Key and start
; ------------------------------------------------------------

; Done in the Auto tab. The free macro has no Auto code: it gets it from the server with the key and starts it as a second script
Auto:
    If (AutoBusy)
        Return

    GuiControlGet, AutoPick,, au2
    GuiControlGet, NoMoney,, au18
    If (HasCard and NoMoney = "") ; the gamepass hides that box, but Auto needs something in it
        GuiControl, ChooseString, au18, Wait and ping
    Gosub, AutoSave
    AutoEmpty := false, AutoBoxSP := AutoPick = "Striking Power"
    For _, v in AutoPick = "Custom Plan" ? PLAN_Load().lines : []
        AutoBoxSP := AutoBoxSP or v.name = "Striking Power"
    For _, v in (AutoBoxSP ? ["au2", "au4", "au6", "au8", "au10", "au16", "au18"] : ["au2", "au10", "au16", "au18"]) {
        GuiControlGet, now,, %v%
        AutoEmpty := AutoEmpty or now = ""
    }

    LicSaid := AutoEmpty ? "Choose something in every box first." : ""

    ; the reader first: K, J and the game are not needed for that, ReaderStep comes back here when it is there
    ReaderTest := !ReaderOk and IsFunc("DEV_NoReader") and Func("DEV_NoReader").Call()
    If (LicSaid = "" and !ReaderOk and (ReaderTest or !RD_Has())) {
        AutoBusy := true
        If (RD_Install(ReaderTest)) {
            GuiControl,, au15, Installing...
            If (OpenTab = "AU")
                Gosub, AutoBoxes
        } Else
            AutoBusy := false
        Return
    }

    If (LicSaid = "") {
        AutoBusy := true
        GuiControl,, au15, Loading...
        Notify("Getting Auto from the server")
        LicFolder := IsFunc("DEV_AutoFolder") ? Func("DEV_AutoFolder").Call() : "" ; only on the PC of the owner
        LicSaid := LIC_StartAuto(SavedKey, LicFolder) ; closes this one when it works
        GuiControl,, au15, Done
        AutoBusy := false

        ; the server does not want this key anymore: back to the key box
        For _, v in ["not found", "revoked", "in use on another PC", "other game"]
            If (LicSaid = LIC_Text(v)) {
                AutoEdit := true, AutoCancel := false
                If (OpenTab = "AU")
                    Gosub, AutoBoxes
            }
    }

    Notify(LicSaid)
    MsgBox, 262192, Kiyoko's Mighty Omega Macro, %LicSaid%
Return

; The key is only saved when the server says it is good, then the options show up
AutoUnlock:
    If (AutoBusy)
        Return

    GuiControlGet, TryKey,, au23
    TryKey := LIC_CleanKey(TryKey)

    If (!LIC_KeyLooksRight(TryKey)) {
        LicSaid := TryKey = "" ? "Paste your Auto key first. You get one on the website, click Get a key." : "This is not a full key. Copy it again, it looks like KYO-XXXX-XXXX-XXXX."
    } else {
        AutoBusy := true
        GuiControl,, au24, Checking...
        LicSaid := LIC_Verify(TryKey, LicWhy) ? "" : LIC_Text(LicWhy)
        GuiControl,, au24, Unlock
        AutoBusy := false
    }

    If (LicSaid != "") {
        Notify(LicSaid)
        MsgBox, 262192, Kiyoko's Mighty Omega Macro, %LicSaid%
        Return
    }

    SavedKey := TryKey, AutoEdit := false, AutoCancel := false
    SEC_Save("Auto", "Key", SavedKey)
    GuiControl,, au23
    Notify("Auto is unlocked")
    If (OpenTab = "AU") ; another tab can be open by now
        Gosub, AutoBoxes
Return

; The old key stays until the new one works. Cancel goes back to the options
AutoChangeKey:
    If (AutoBusy)
        Return
    AutoEdit := true, AutoCancel := true
    GuiControl,, au23
    Gosub, AutoBoxes
Return

AutoCancelKey:
    If (AutoBusy)
        Return
    AutoEdit := false, AutoCancel := false
    GuiControl,, au23
    Gosub, AutoBoxes
Return

GetKey:
    Run, % LIC_URL "/games/mighty-omega#pricing"
Return

; ------------------------------------------------------------
; The ? next to No card or no money
; ------------------------------------------------------------

BuildMoney:
    Gui, Add, Text, x80 y48 vmo1, What happens when food, the bed or the training can't be paid.
    Gui, Add, Picture, w9 h9 x459 y44 vmo2 gTabAuto, assets\icons\buttons\close.png

    ; mo3 to mo12: a normal training
    Gui, Add, Text, x80 y89 vmo3, Pings you once and tries again every 30 minutes.
    Gui, Add, Text, x80 y102 vmo4, Press K to try right away.
    Gui, Add, Text, x80 y141 vmo5, Sends you a message and closes Roblox.
    Gui, Add, Text, x80 y179 vmo6, Sends you a message and turns off your PC.
    Gui, Add, Text, x80 y223 vmo7, It always waits and pings`, so there is nothing to choose.
    Gui, Font, Bold
    Gui, Add, Text, x80 y74 vmo8, Wait and ping
    Gui, Add, Text, x80 y126 vmo9, Exit Roblox
    Gui, Add, Text, x80 y164 vmo10, Shutdown
    Gui, Add, Text, x80 y208 vmo11, With the Permanent Card gamepass

    ; mo13 to mo27: a plan
    Gui, Add, Text, x80 y74 vmo13, Skip to the next one
    Gui, Add, Text, x80 y126 vmo14, Wait and ping
    Gui, Add, Text, x80 y190 vmo15, Example
    Gui, Font, Norm
    Gui, Add, Text, x80 y89 vmo16, Goes on with your next training and tries this one later.
    Gui, Add, Text, x80 y102 vmo17, Nothing works? Then it waits and pings you.
    Gui, Add, Text, x80 y141 vmo18, Stays on this training`, pings you once and tries again
    Gui, Add, Text, x80 y154 vmo19, every 30 minutes. Press K to try right away.
    Gui, Add, Progress, x80 y180 w382 h1 BackgroundC8C8C8 vmo20
    Gui, Add, Text, x80 y206 vmo21, Your plan is Stamina`, then Solo Durability. You have no cash
    Gui, Add, Text, x80 y220 vmo22, on you`, but money in the bank.
    Gui, Font, c0A58B8
    Gui, Add, Text, x80 y240 vmo23, Skip:
    Gui, Add, Text, x80 y254 vmo24, Wait:
    Gui, Font, cBlack
    Gui, Add, Text, x116 y240 vmo25, does Solo Durability`, your card pays for it.
    Gui, Add, Text, x116 y254 vmo26, does nothing until you have cash for Stamina.
Return

; Only explains what can be picked right now
PageMoney:
    OpenTab := "MO"
    HoldDraw()
    GuiControl,, title, % Chr(0x1F501) " No card or no money"
    HideOthers("Money")
    Loop, 26
        GuiControl, % A_Index <= 2 or (A_Index >= 13) = (InPlan ? 1 : 0) ? "Show" : "Hide", mo%A_Index%
    If (OnlyCash) { ; the gamepass does nothing there
        GuiControl, Hide, mo7
        GuiControl, Hide, mo11
    }
    DrawNow()
Return
