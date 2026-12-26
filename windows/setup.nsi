Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!define PRODUCT "Codex Vibe Learning"
!define UNKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\CodexVibeLearning"
!define URL "https://github.com/Lewis-xx/codex-vibe-learning"
Name "${PRODUCT}"
OutFile "${OUTDIR}\Codex-Vibe-Learning-${VERSION}-Windows-x64-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\CodexVibeLearning"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 32
ManifestDPIAware true
AutoCloseWindow true
ShowInstDetails nevershow
ShowUninstDetails nevershow
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${PRODUCT}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "${PRODUCT} Windows x64 安装程序"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "CompanyName" "Lewis-xx"
VIAddVersionKey "LegalCopyright" "Tasihi89 and contributors (MIT)"
!define MUI_ICON "${PAYLOAD}\app\vibe-learning.ico"
!define MUI_UNICON "${PAYLOAD}\app\vibe-learning.ico"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "SimpChinese"
BrandingText "${PRODUCT}  ${VERSION}"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP|MB_OK "本安装包需要 64 位 Windows。" /SD IDOK
    Abort
  ${EndIf}
  SetShellVarContext current
  StrCpy $INSTDIR "$LOCALAPPDATA\Programs\CodexVibeLearning"
FunctionEnd

Section "Install"
  IfFileExists "$INSTDIR\CodexVibeLearning.exe" 0 +2
    ExecWait '"$INSTDIR\CodexVibeLearning.exe" stop'
  SetOutPath "$INSTDIR"
  File /r "${PAYLOAD}\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\${PRODUCT}"
  CreateShortcut "$DESKTOP\${PRODUCT}.lnk" "$INSTDIR\CodexVibeLearning.exe"
  CreateShortcut "$SMPROGRAMS\${PRODUCT}\${PRODUCT}.lnk" "$INSTDIR\CodexVibeLearning.exe"
  CreateShortcut "$SMPROGRAMS\${PRODUCT}\停止本机服务.lnk" "$INSTDIR\CodexVibeLearning.exe" "stop"
  CreateShortcut "$SMPROGRAMS\${PRODUCT}\卸载.lnk" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${UNKEY}" "DisplayName" "${PRODUCT}"
  WriteRegStr HKCU "${UNKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNKEY}" "DisplayIcon" "$INSTDIR\CodexVibeLearning.exe"
  WriteRegStr HKCU "${UNKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNKEY}" "Publisher" "Lewis-xx"
  WriteRegStr HKCU "${UNKEY}" "URLInfoAbout" "${URL}"
  WriteRegStr HKCU "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNKEY}" "NoRepair" 1
  WriteRegDWORD HKCU "${UNKEY}" "EstimatedSize" ${SIZEKB}
  IfSilent +2
    Exec '"$INSTDIR\CodexVibeLearning.exe"'
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  StrCmp $INSTDIR "$LOCALAPPDATA\Programs\CodexVibeLearning" +2
    Abort
  IfFileExists "$INSTDIR\CodexVibeLearning.exe" 0 +2
    ExecWait '"$INSTDIR\CodexVibeLearning.exe" stop'
  Delete "$DESKTOP\${PRODUCT}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT}\${PRODUCT}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT}\停止本机服务.lnk"
  Delete "$SMPROGRAMS\${PRODUCT}\卸载.lnk"
  RMDir "$SMPROGRAMS\${PRODUCT}"
  !include "${OUTDIR}\remove-files.nsh"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${UNKEY}"
SectionEnd
