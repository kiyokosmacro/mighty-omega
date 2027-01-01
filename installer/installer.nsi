; ============================================================
; installer/installer.nsi
; The setup of Kiyoko's Mighty Omega Macro. build.ps1 calls this, do not run it alone.
; Installs for the current user only, so Windows never asks for admin rights.
;
; Copyright (c) 2026 fr0st (https://fr0st.xyz)
; PolyForm Noncommercial 1.0.0, see LICENSE.
; Contributions are welcome. Do not sell this code.
; ============================================================

Unicode true
!include MUI2.nsh
!include LogicLib.nsh
!include Sections.nsh
!include FileFunc.nsh

; ------------------------------------------------------------
; Names
; ------------------------------------------------------------

!define PRODUCT "Kiyoko's Mighty Omega Macro"
!define APP "Kiyoko's Mighty Omega Macro" ; the name of its exe
!define OLD "Kiyoko's Macro" ; its name before 29 Dec 2026, gets removed
!define PVP "Kiyoko's PvP"
!define COOK "Kiyoko's AutoCook"
; TEST = own folder names, so a test never touches the real installation or the settings
!ifdef TEST
  !define ID "KiyokoMacroTest"
  !define LINK " (test)"
!else
  !define ID "KiyokoMacro"
  !define LINK ""
!endif
!define UNKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${ID}"

Name "${PRODUCT}"
OutFile "${OUT}"
BrandingText "${PRODUCT} ${MACRO_VERSION}"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\${ID}"
InstallDirRegKey HKCU "${UNKEY}" "InstallLocation"
SetCompressor /SOLID lzma
VIProductVersion "${MACRO_VERSION}.0"
VIAddVersionKey "ProductName" "${PRODUCT}"
VIAddVersionKey "CompanyName" "fr0st"
VIAddVersionKey "FileDescription" "${PRODUCT} Setup"
VIAddVersionKey "FileVersion" "${MACRO_VERSION}"
VIAddVersionKey "ProductVersion" "${MACRO_VERSION}"
VIAddVersionKey "LegalCopyright" "fr0st"

; ------------------------------------------------------------
; Pages
; ------------------------------------------------------------

!define MUI_ICON "${SRC}\assets\logos\macro\logo_tray.ico"
!define MUI_UNICON "${SRC}\assets\logos\macro\logo_tray.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${SRC}\installer\side.bmp"
!define MUI_COMPONENTSPAGE_SMALLDESC
!define MUI_PAGE_HEADER_TEXT "What do you want to install?"
!define MUI_PAGE_HEADER_SUBTEXT "You can change this later, just run the setup again."
!define MUI_COMPONENTSPAGE_TEXT_TOP "Tick what you want, then click Install."
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE CheckChoice
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "Done"
!define MUI_FINISHPAGE_TEXT "You can find it in the Windows search, type Kiyoko.$\r$\n$\r$\nUpdates and new installs keep your settings."
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Open it now"
!define MUI_FINISHPAGE_RUN_FUNCTION OpenApp
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; ------------------------------------------------------------
; Waiting for open apps
; ------------------------------------------------------------

; Waits until an app is closed. A file that runs can not be opened for writing
!macro WAITCLOSED un
Function ${un}WaitClosed
  Exch $0 ; the name of the app
  Push $1
  Push $2
  StrCpy $2 0
  ${Do}
    ${IfNot} ${FileExists} "$INSTDIR\$0.exe"
      ${ExitDo}
    ${EndIf}
    ClearErrors
    FileOpen $1 "$INSTDIR\$0.exe" a
    ${IfNot} ${Errors}
      FileClose $1
      ${ExitDo}
    ${EndIf}
    ${If} ${Silent}
      IntOp $2 $2 + 1
      ${If} $2 > 40 ; 10 seconds
        SetErrorLevel 3
        Quit
      ${EndIf}
      Sleep 250
    ${Else}
      MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$0 is still open.$\r$\nClose it (right click on its icon next to the clock, then Close) and click Retry." IDRETRY +2
      Quit
    ${EndIf}
  ${Loop}
  Pop $2
  Pop $1
  Pop $0
FunctionEnd
!macroend
!insertmacro WAITCLOSED ""
!insertmacro WAITCLOSED "un."

; ------------------------------------------------------------
; What gets installed
; ------------------------------------------------------------

Section "${APP}" SecMacro
  SetOutPath "$INSTDIR"
  File "${SRC}\${APP}.exe"
  CreateShortcut "$SMPROGRAMS\${APP}${LINK}.lnk" "$INSTDIR\${APP}.exe"
  Delete "$INSTDIR\${OLD}.exe"
  Delete "$SMPROGRAMS\${OLD}${LINK}.lnk"
  Delete "$DESKTOP\${OLD}${LINK}.lnk"
SectionEnd

Section /o "${PVP}" SecPvp
  SetOutPath "$INSTDIR"
  File "${SRC}\${PVP}.exe"
  CreateShortcut "$SMPROGRAMS\${PVP}${LINK}.lnk" "$INSTDIR\${PVP}.exe"
SectionEnd

Section /o "${COOK}" SecCook
  SetOutPath "$INSTDIR"
  File "${SRC}\${COOK}.exe"
  CreateShortcut "$SMPROGRAMS\${COOK}${LINK}.lnk" "$INSTDIR\${COOK}.exe"
SectionEnd

Section "Desktop shortcuts" SecDesk
  SetOutPath "$INSTDIR"
  ${If} ${FileExists} "$INSTDIR\${APP}.exe"
    CreateShortcut "$DESKTOP\${APP}${LINK}.lnk" "$INSTDIR\${APP}.exe"
  ${EndIf}
  ${If} ${FileExists} "$INSTDIR\${PVP}.exe"
    CreateShortcut "$DESKTOP\${PVP}${LINK}.lnk" "$INSTDIR\${PVP}.exe"
  ${EndIf}
  ${If} ${FileExists} "$INSTDIR\${COOK}.exe"
    CreateShortcut "$DESKTOP\${COOK}${LINK}.lnk" "$INSTDIR\${COOK}.exe"
  ${EndIf}
SectionEnd

Section "-both"
  SetOutPath "$INSTDIR\assets"
  File /r "${SRC}\assets\icons"
  SetOutPath "$INSTDIR\assets\logos"
  File /r "${SRC}\assets\logos\macro"
  File /r "${SRC}\assets\logos\pvp"
  File /r "${SRC}\assets\logos\cook"
  SetOutPath "$INSTDIR"
  File "${SRC}\LICENSE"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${UNKEY}" "DisplayName" "${PRODUCT}${LINK}"
  WriteRegStr HKCU "${UNKEY}" "DisplayVersion" "${MACRO_VERSION}"
  WriteRegStr HKCU "${UNKEY}" "Publisher" "fr0st"
  WriteRegStr HKCU "${UNKEY}" "DisplayIcon" "$INSTDIR\assets\logos\macro\logo_tray.ico"
  WriteRegStr HKCU "${UNKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNKEY}" "URLInfoAbout" "https://github.com/kiyokosmacro/mighty-omega"
  WriteRegStr HKCU "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNKEY}" "EstimatedSize" 8000
  WriteRegDWORD HKCU "${UNKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNKEY}" "NoRepair" 1
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecMacro} "The main macro. Trains your character for you."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPvp} "Small macros that help you in fights."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecCook} "Cooks food for you."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesk} "Puts what you install on the desktop."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

; ------------------------------------------------------------
; Start and end of the setup
; ------------------------------------------------------------

; Installed already: tick what is there. A silent update then only updates that
Function .onInit
  ${If} ${FileExists} "$INSTDIR\${APP}.exe"
  ${OrIf} ${FileExists} "$INSTDIR\${OLD}.exe"
  ${OrIf} ${FileExists} "$INSTDIR\${PVP}.exe"
  ${OrIf} ${FileExists} "$INSTDIR\${COOK}.exe"
    !insertmacro UnselectSection ${SecMacro}
    !insertmacro UnselectSection ${SecDesk}
    ${If} ${FileExists} "$INSTDIR\${APP}.exe"
    ${OrIf} ${FileExists} "$INSTDIR\${OLD}.exe"
      !insertmacro SelectSection ${SecMacro}
    ${EndIf}
    ${If} ${FileExists} "$INSTDIR\${PVP}.exe"
      !insertmacro SelectSection ${SecPvp}
    ${EndIf}
    ${If} ${FileExists} "$INSTDIR\${COOK}.exe"
      !insertmacro SelectSection ${SecCook}
    ${EndIf}
    ${If} ${FileExists} "$DESKTOP\${APP}${LINK}.lnk"
    ${OrIf} ${FileExists} "$DESKTOP\${OLD}${LINK}.lnk"
    ${OrIf} ${FileExists} "$DESKTOP\${PVP}${LINK}.lnk"
    ${OrIf} ${FileExists} "$DESKTOP\${COOK}${LINK}.lnk"
      !insertmacro SelectSection ${SecDesk}
    ${EndIf}
  ${EndIf}
  ; /PVP ticks PvP too
  ${GetParameters} $R0
  ClearErrors
  ${GetOptions} $R0 "/PVP" $R1
  ${IfNot} ${Errors}
    !insertmacro SelectSection ${SecPvp}
  ${EndIf}
  ${If} ${Silent}
    Push "${APP}"
    Call WaitClosed
    Push "${OLD}"
    Call WaitClosed
    Push "${PVP}"
    Call WaitClosed
    Push "${COOK}"
    Call WaitClosed
  ${EndIf}
FunctionEnd

Function CheckChoice
  ${IfNot} ${SectionIsSelected} ${SecMacro}
  ${AndIfNot} ${SectionIsSelected} ${SecPvp}
  ${AndIfNot} ${SectionIsSelected} ${SecCook}
    MessageBox MB_OK|MB_ICONINFORMATION "Tick at least one app first."
    Abort
  ${EndIf}
  Push "${APP}"
  Call WaitClosed
  Push "${OLD}"
  Call WaitClosed
  Push "${PVP}"
  Call WaitClosed
  Push "${COOK}"
  Call WaitClosed
FunctionEnd

; After an update from the app: /OPEN=m, p, t (PvP only next to the clock) or c (AutoCook) opens what was open before
Function .onInstSuccess
  ${GetParameters} $R0
  ClearErrors
  ${GetOptions} $R0 "/OPEN=" $R1
  ${If} ${Errors}
    Return
  ${EndIf}
  SetOutPath "$INSTDIR"
  ${Do}
    StrCpy $R2 $R1 1
    StrCpy $R1 $R1 "" 1
    ${If} $R2 == ""
      ${ExitDo}
    ${ElseIf} $R2 == "m"
      Exec `"$INSTDIR\${APP}.exe"`
    ${ElseIf} $R2 == "p"
      Exec `"$INSTDIR\${PVP}.exe"`
    ${ElseIf} $R2 == "c"
      Exec `"$INSTDIR\${COOK}.exe"`
    ${ElseIf} $R2 == "t"
      Exec `"$INSTDIR\${PVP}.exe" /tray`
    ${EndIf}
  ${Loop}
FunctionEnd

Function OpenApp
  SetOutPath "$INSTDIR"
  ${If} ${SectionIsSelected} ${SecMacro}
    Exec `"$INSTDIR\${APP}.exe"`
  ${ElseIf} ${SectionIsSelected} ${SecCook}
    Exec `"$INSTDIR\${COOK}.exe"`
  ${Else}
    Exec `"$INSTDIR\${PVP}.exe"`
  ${EndIf}
FunctionEnd

; ------------------------------------------------------------
; Uninstall
; ------------------------------------------------------------

Section "Uninstall"
  Push "${APP}"
  Call un.WaitClosed
  Push "${OLD}"
  Call un.WaitClosed
  Push "${PVP}"
  Call un.WaitClosed
  Push "${COOK}"
  Call un.WaitClosed
  ; only our own files, never the whole folder
  Delete "$INSTDIR\${APP}.exe"
  Delete "$INSTDIR\${OLD}.exe"
  Delete "$INSTDIR\${PVP}.exe"
  Delete "$INSTDIR\${COOK}.exe"
  Delete "$INSTDIR\LICENSE"
  RMDir /r "$INSTDIR\assets\icons"
  RMDir /r "$INSTDIR\assets\logos\macro"
  RMDir /r "$INSTDIR\assets\logos\pvp"
  RMDir /r "$INSTDIR\assets\logos\cook"
  RMDir "$INSTDIR\assets\logos"
  RMDir "$INSTDIR\assets"
  Delete "$INSTDIR\update_test.ini"
  Delete "$INSTDIR\Uninstall.exe"
  SetOutPath "$TEMP"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\${APP}${LINK}.lnk"
  Delete "$SMPROGRAMS\${PVP}${LINK}.lnk"
  Delete "$SMPROGRAMS\${COOK}${LINK}.lnk"
  Delete "$DESKTOP\${APP}${LINK}.lnk"
  Delete "$DESKTOP\${PVP}${LINK}.lnk"
  Delete "$DESKTOP\${COOK}${LINK}.lnk"
  DeleteRegKey HKCU "${UNKEY}"
  DeleteRegValue HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "${APP}${LINK}"
  RMDir /r "$LOCALAPPDATA\${ID}\Update"
!ifndef TEST
  DeleteRegValue HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "${PVP}"
!endif
  MessageBox MB_YESNO|MB_ICONQUESTION|MB_DEFBUTTON2 "Delete your settings too?$\r$\nThat is your webhook and other options." /SD IDNO IDNO keep
    Delete "$LOCALAPPDATA\${ID}\settings.ini"
    Delete "$LOCALAPPDATA\${ID}\pvp.ini"
    Delete "$LOCALAPPDATA\${ID}\cook.ini"
    Delete "$LOCALAPPDATA\${ID}\updates.ini"
    Delete "$LOCALAPPDATA\${ID}\stats.ini"
    RMDir /r "$LOCALAPPDATA\${ID}\Pictures"
    RMDir "$LOCALAPPDATA\${ID}"
  keep:
SectionEnd
