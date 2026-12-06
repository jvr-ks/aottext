; aottextConfig.ahk
; Part of aottext.ahk

;-------------------------------- readConfig --------------------------------
readConfig(){
  global  
  local e
  
  ; config section:
  guiMainFontName := IniRead(configFile, "config", "guiMainFontName", guiMainfontNameDefault)
  guiMainFontSize := IniRead(configFile, "config", "guiMainFontSize", guiMainFontSizeDefault)

  guiMainEditFontName := IniRead(configFile, "config", "guiMainEditFontName", guiMainEditFontNameDefault)
  guiMainEditFontSize := IniRead(configFile, "config", "guiMainEditFontSize", guiMainEditFontSizeDefault)
  aottextHotkey := IniRead(configFile, "config", "aottextHotkey", aottextHotkeyDefault)
  
  insertUnicodeFile:= IniRead(configFile, "config", "insertUnicodeFile", insertUnicodeFileDefault)
  
  ; user section:
  selectedFolder := IniRead(configFile, "user", "selectedFolder", selectedFolderDefault)
  
  alwaysontop := IniRead(configFile, "user", "alwaysontop", alwaysontopDefault)
  autosmall := IniRead(configFile, "user", "autosmall", autosmallDefault)
  smodeAutoleave := IniRead(configFile, "user", "smodeAutoleave", smodeAutoleaveDefault)
  
  nowrapNMode := IniRead(configFile, "user", "nowrapNMode", nowrapNModeDefault)
  nowrapVMode := IniRead(configFile, "user", "nowrapVMode", nowrapVModeDefault)
  nowrapSMode := IniRead(configFile, "user", "nowrapSMode", nowrapSModeDefault)
  nowrapFsMode := IniRead(configFile, "user", "nowrapFsMode", nowrapFsModeDefault)

  wheelPosition := IniRead(configFile, "user", "wheelPosition", 1)
  
  smodeTransparency := IniRead(configFile, "config", "smodeTransparency", 255)
  
  autosmallSpeed := IniRead(configFile, "config", "autosmallSpeed", autosmallSpeedDefault)
  
  try
    Hotkey(aottextHotkey, hideGuiMainHotkey, "ON")
  catch as e {
    msgbox("Error creating Hotkey!`n`nwhat: " e.what "`nfile: " e.file 
    . "`nline: " e.line "`nmessage: " e.message "`nextra: " e.extra,, 16) 
  }
}
;-------------------------------- saveConfig --------------------------------
saveConfig(){
  global
  
  ; config section:
  IniWrite "`"" guiMainFontName "`"", configFile, "config", "guiMainFontName"
  IniWrite guiMainFontSize, configFile, "config", "guiMainFontSize"
  IniWrite "`"" guiMainEditFontName "`"", configFile, "config", "guiMainEditFontName"
  IniWrite guiMainEditFontSize, configFile, "config", "guiMainEditFontSize"

  IniWrite "`"" aottextHotkey "`"", configFile, "config", "aottextHotkey"
  IniWrite "`"" insertUnicodeFile "`"", configFile, "config", "insertUnicodeFile"
  
  IniWrite smodeTransparency, configFile, "config", "smodeTransparency"
  
  IniWrite autosmallSpeed, configFile, "config", "autosmallSpeed"
  
  
  ; user section:
  IniWrite "`"" selectedFolder "`"", configFile, "user", "selectedFolder"
  IniWrite alwaysontop, configFile, "user", "alwaysontop"
  IniWrite autosmall, configFile, "user", "autosmall"
  IniWrite smodeAutoleave, configFile, "user", "smodeAutoleave"
  IniWrite nowrapNMode, configFile, "user", "nowrapNMode"
  IniWrite nowrapSMode, configFile, "user", "nowrapSMode"
  IniWrite nowrapVMode, configFile, "user", "nowrapVMode"
  IniWrite nowrapFsMode, configFile, "user", "nowrapFsMode"
  
}
;-------------------------------- readGuiData --------------------------------
readGuiData(){
  global 
  
  guiMainNModePosX := IniRead(configFile, "gui", "guiMainNModePosX", guiMainNModePosXDefault)
  guiMainNModePosY := IniRead(configFile, "gui", "guiMainNModePosY", guiMainNModePosYDefault)
  guiMainNModeWidth := IniRead(configFile, "gui", "guiMainNModeWidth", guiMainNModeWidthDefault)
  guiMainNModeHeight := IniRead(configFile, "gui", "guiMainNModeHeight", guiMainNModeHeightDefault)
  guiMainClientNModeWidth := IniRead(configFile, "gui", "guiMainClientNModeWidth", guiMainClientNModeWidthDefault)
  guiMainClientNModeHeight := IniRead(configFile, "gui", "guiMainClientNModeHeight", guiMainClientNModeHeightDefault)
  
  guiMainVModePosX := IniRead(configFile, "gui", "guiMainVModePosX", guiMainVModePosXDefault)
  guiMainVModePosY := IniRead(configFile, "gui", "guiMainVModePosY", guiMainVModePosYDefault)
  guiMainVModeWidth := IniRead(configFile, "gui", "guiMainVModeWidth", guiMainVModeWidthDefault)
  guiMainVModeHeight := IniRead(configFile, "gui", "guiMainVModeHeight", guiMainVModeHeightDefault)
  guiMainClientVModeWidth := IniRead(configFile, "gui", "guiMainClientVModeWidth", guiMainClientVModeWidthDefault)
  guiMainClientVModeHeight := IniRead(configFile, "gui", "guiMainClientVModeHeight", guiMainClientVModeHeightDefault)
  
  guiMainSModePosX := IniRead(configFile, "gui", "guiMainSModePosX", guiMainSModePosXDefault)
  guiMainSModePosY := IniRead(configFile, "gui", "guiMainSModePosY", guiMainSModePosYDefault)
  guiMainSModeWidth := IniRead(configFile, "gui", "guiMainSModeWidth", guiMainSModeWidthDefault)
  guiMainSModeHeight := IniRead(configFile, "gui", "guiMainSModeHeight", guiMainSModeHeightDefault)
  guiMainClientSModeWidth := IniRead(configFile, "gui", "guiMainClientSModeWidth", guiMainClientSModeWidthDefault)
  guiMainClientSModeHeight := IniRead(configFile, "gui", "guiMainClientSModeHeight", guiMainClientSModeHeightDefault)

  guiMainFsModePosX := IniRead(configFile, "gui", "guiMainFsModePosX", guiMainFsModePosXDefault)
  guiMainFsModePosY := IniRead(configFile, "gui", "guiMainFsModePosY", guiMainFsModePosYDefault)
  guiMainFsModeWidth := IniRead(configFile, "gui", "guiMainFsModeWidth", guiMainFsModeWidthDefault)
  guiMainFsModeHeight := IniRead(configFile, "gui", "guiMainFsModeHeight", guiMainFsModeHeightDefault)
  guiMainClientFsModeWidth := IniRead(configFile, "gui", "guiMainClientFsModeWidth", guiMainClientFsModeWidthDefault)
  guiMainClientFsModeHeight := IniRead(configFile, "gui", "guiMainClientFsModeHeight", guiMainClientFsModeHeightDefault)

  paddingBottom := IniRead(configFile, "gui", "paddingBottom", paddingBottomDefault)


  ;dpiCorrect := A_ScreenDPI / dpiScale
  
  checkGuiMainposition()

}
;--------------------------- checkGuiMainposition ---------------------------
checkGuiMainposition(){
  global
  
  minPosLeft := 100 - guiMainClientNModeWidth
  minPosTop := 50 - guiMainClientNModeHeight
  maxPosLeft := (A_ScreenWidth - 200)
  maxPosTop := (A_ScreenHeight - 100)
  
  guiMainNModePosX := max(guiMainNModePosX, minPosLeft)
  guiMainNModePosY := max(guiMainNModePosY, minPosTop)
  
  guiMainNModePosX := min(guiMainNModePosX, maxPosTop)
  guiMainNModePosY := min(guiMainNModePosY, maxPosLeft)
}
;-------------------------------- editConfig --------------------------------
editConfig(*){
  global 
  local result

  guiMain.Hide
  guiMainMode := 4
  
  RunWait(configFile)
  
  A_Clipboard := clipboardSave

  reloadScript()
}
;----------------------------------------------------------------------------


