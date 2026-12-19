; aottextMainWindow.ahk
; Part of aottext.ahk

;--------------------------------- mainWindow ---------------------------------
mainWindow(hide := 0) {
  global
  local arrow, checkmark, buttonCheckmarkarrow, toDo, buttontoDoarrow, memory

  MainMenu := MenuBar()
  
  MainMenu.Add("SMode", SModeAction) ; Hide / Save / Reset
  MainMenu.Add("NMode", NModeAction)
  MainMenu.Add("VMode", VModeAction)
  MainMenu.Add("FsMode", FsModeAction)
  MainMenu.Add("|<-", historyBackwardFirst)
  MainMenu.Add("⇐", historyBackward10)
  MainMenu.Add("<-", historyBackward)
  MainMenu.Add("->", historyFoward)
  MainMenu.Add("⇒", historyFoward10)
  MainMenu.Add("->|", historyFowardFirst)
  MainMenu.Add("Actions", MainMenuActions)
  MainMenu.Add("Settings", MainMenuSettings)

  MainMenu.Add("To trash", moveToTrash)
  
  MainMenu.Add("Save", saveUncon)
  MainMenu.Add("Save (as new file)", saveAsNew)
  MainMenu.Add("Folders", MainMenuFolders)
  MainMenu.Add("Help", MainMenuHelp)
  MainMenu.Add("Exit", exitFunction) ; Exit / Cancel
  MainMenu.Add("Insert", MainMenuInsert)

  guiMain := Gui("+Lastfound +OwnDialogs +Resize +AlwaysOnTop -0x30000" , app, guiMainEvents)
  guiMainHWND := guiMain.hwnd
  
  if (!alwaysontop)
    WinSetAlwaysOnTop 0

  guiMain.MenuBar := mainMenu
  guiMain.SetFont("s" . guiMainFontSize, guiMainFontName)
  
  sbunit := 0.005

  sbparts1 := 20 ; sum of parts must be <= 200
  sbparts2 := 10
  sbparts3 := 15
  sbparts4 := 15
  sbparts5 := 20
  sbparts6 := 30
  sbparts7 := 20
  
  
  sbs1 := Round(sbunit * sbparts1 * guiMainClientNModeWidth)
  sbs2 := Round(sbunit * sbparts2 * guiMainClientNModeWidth)
  sbs3 := Round(sbunit * sbparts3 * guiMainClientNModeWidth)
  sbs4 := Round(sbunit * sbparts4 * guiMainClientNModeWidth)
  sbs5 := Round(sbunit * sbparts5 * guiMainClientNModeWidth)
  sbs6 := Round(sbunit * sbparts6 * guiMainClientNModeWidth)
  sbs7 := Round(sbunit * sbparts7 * guiMainClientNModeWidth)
  ; sbs8 last takes remaining space
  
  SB := guiMain.Add("StatusBar")
  
  SB.SetParts(sbs1, sbs2, sbs3, sbs4, sbs5, sbs6, sbs7)
  updateMainSB()

  guiMain.Show("hide")
;------------------------------- AddScintilla -------------------------------
  guiMainEdit := guiMain.AddScintilla("x0 y0 h100 DefaultOpt LightTheme")
  
  setLexer(guiMainEdit) ;TODO
  
  guiMainEdit.Doc.ptr := guiMainEdit.Doc.Create(500000+100)

  guiMainEdit.Tab.Use := false
  guiMainEdit.Tab.Width := 2
  guiMainEdit.Margin.Width := 10
  guiMainEdit.Margin.Type := 0
  
  guiMainEdit.AutoSizeNumberMargin := true
  
  guiMainHwnd := guiMain.Hwnd
  guiMainEditHwnd := guiMainEdit.Hwnd
  
 if (alwaysontop)
    WinSetAlwaysOnTop(1, "ahk_id " guiMainHwnd)
  
  if (hide){
    guiMain.Hide
    guiMode := 3
    tipTop("Started " . app . "`nHotkey is: " . aottextHotkey, 9, 5000)
  }
  
  GuiEditFontsMenu.Check(ScintillaFontName)
  GuiEditFontSizeMenu.Check(ScintillaFontSize) 
  
  HotIfWinActive("appname")
  Hotkey("^f", findText)
  
  guiMain.Move(guiMainNModePosX, guiMainNModePosY, guiMainNModeWidth, guiMainNModeHeight)
  
  mainEditNModeWidth := guiMainClientNModeWidth
  mainEditNModeHeight := guiMainClientNModeHeight - paddingBottom
  
  guiMainEdit.Move(,, mainEditNModeWidth, mainEditNModeHeight)
      
  guiMain.Show
  
  guiMain.OnEvent("Size", guiMain_Size, 1)
  guiMain.OnEvent("Close", (*) => exitFunction())
  OnMessage(0x03, moveEventSwitch)
}
;----------------------------- class guiMainEvents -----------------------------
class guiMainEvents
{
    ; These are static because we use MyGuiEvents and not MyGuiEvents().
    static MessageFormat := "{1} was clicked."
    
    static CtrlFocused(Ctrl, *)
    {
        Ctrl.GetPos(&X, &Y, &W)
        ToolTip Ctrl.Name " has focus", X + W, Y
    }
    
    static CtrlUnfocused(Ctrl, *)
    {
        ToolTip
    }
    
    static ButtonClicked(Ctrl, *)
    {
        ToolTip
        MsgBox Format(this.MessageFormat, Ctrl.Text)
    }
}
;------------------------------- updateMainSB -------------------------------
updateMainSB(){
  global
  local mem, showNotEmpty
  
  showNotEmpty := ""
  if (allfiles.Length > 0){
    showNotEmpty := getFromAllfiles()
  }
  
  mem := "?"
  try {
    mem := getProcessMemoryUsage()
  }
  
  SB.SetText(" [" . Format("{1:05u}", wheelPosition) . "]", 1)
  SB.SetText(" " . alwaysontop ? "[AOT]":"", 2)
  SB.SetText(" " . autosmall ? "[Asmall]":"", 3)
  SB.SetText(" " . smodeAutoleave ? "[Aleave]":"", 4)
  SB.SetText(" " . configFile, 5)
  SB.SetText(" [" ScintillaFontName "]", 6)
  SB.SetText(" [" mem " MB]", 7)
  SB.SetText(" " . selectedFolder . showNotEmpty, 8)  
}
;------------------------ guiMainEditUpdateParameter ------------------------
guiMainEditUpdateParameter(*){
  global 
  local guiCtrlObj, CurrentCol, CurrentLine, oSaved

  guiCtrlObj := guiMain.FocusedCtrl
  if (IsObject(guiCtrlObj)){
    CurrentCol := EditGetCurrentCol(guiCtrlObj)
    CurrentLine := EditGetCurrentLine(guiCtrlObj)
  }
}
;---------------------------- updatecurrentFile ----------------------------
updatecurrentFile(){
  global 

  updateMainSB()
  wheelPositionSave()
}
;----------------------------- wheelPositionSave -----------------------------
wheelPositionSave(){
  IniWrite wheelPosition, configFile, "user", "wheelPosition"
}
;-------------------------------- NModeAction --------------------------------
NModeAction(*){
  global

  guiMainMode := 0
  lastGuiMainMode := 0
  
  ; move to normal position
  guiMain.move(guiMainNModePosX, guiMainNModePosY, guiMainNModeWidth, guiMainNModeHeight)
  mainEditWidth := (guiMainClientNModeWidth)
  mainEditHeight := (guiMainClientNModeHeight - paddingBottom)
  guiMainEdit.Move(,, mainEditWidth, mainEditHeight)
  WinSetTransparent("Off", guiMain.hwnd)
  setAOT()
  
  if (autosmall){
    SetTimer(checkFocus, 0)
    SetTimer(checkFocus, autosmallSpeed)
  }
  guiMain.Restore
}
;-------------------------------- VModeAction --------------------------------
VModeAction(*){
  global 
  
  guiMainMode := 1
  lastGuiMainMode := 1

  ; move to VMode position
  guiMain.move(guiMainVModePosX, guiMainVModePosY, guiMainVModeWidth, guiMainVModeHeight)
  mainEditVModeWidth := (guiMainClientVModeWidth)
  mainEditVModeHeight := (guiMainClientVModeHeight - paddingBottom)
  guiMainEdit.Move(,, mainEditVModeWidth, mainEditVModeHeight)
  WinSetTransparent("Off", guiMain.hwnd)
  setAOT()
  guiMain.Restore
}
;------------------------------- SModeAction -------------------------------
SModeAction(*){
  global

  saveIfChanged()
  guiMainMode := 2
  lastGuiMainMode := 2

  ; move to SMode position
  guiMain.move(guiMainSModePosX, guiMainSModePosY, guiMainSModeWidth, guiMainSModeHeight)
  mainEditWidth := (guiMainClientSModeWidth)
  mainEditHeight := (guiMainClientSModeHeight - paddingBottom)
  guiMainEdit.Move(,, mainEditWidth, mainEditHeight)
  WinSetTransparent(smodeTransparency, guiMain.hwnd)
  setAOT()
  guiMain.Restore
}
;------------------------------- FsModeAction -------------------------------
FsModeAction(*){
  global

  guiMainMode := 3
  lastGuiMainMode := 3

  ; move to fullscreen position
  guiMain.move(guiMainFsModePosX, guiMainFsModePosY, guiMainFsModeWidth, guiMainFsModeHeight)
  mainEditWidth := (guiMainClientFsModeWidth)
  mainEditHeight := (guiMainClientFsModeHeight - paddingBottom)
  guiMainEdit.Move(,, mainEditWidth, mainEditHeight)
  ; force "-alwaysontop"
  guiMain.Opt("-alwaysontop")
  WinSetTransparent("Off", guiMain.hwnd)
  guiMain.Restore
}
;-------------------------------- saveConfig --------------------------------
saveNewConfig(*){
  global
  
  disableChangesStore()

  FileDelete(configFile)
  FileAppend(guiMainEdit.Text, configFile, "UTF-8-RAW `n")
  
  FileDelete(configFile)
  FileAppend(guiMainEdit.Text, configFile, "UTF-8-RAW `n")
  
  setTextToGuiMainEdit(actualContent)
  contentIsTemporary := 0
  
  reloadScript()
  
  return
}
;------------------------------ moveEventSwitch ------------------------------
moveEventSwitch(p1, p2, p3, p4, *){
  global
  local h1
  
  if (inhibitMoveChange)
    return
  
  Switch  p4
  {
    Case guiMainHwnd:
      guiMain_Move()
  }
}
;------------------------------- guiMain_Size -------------------------------
guiMain_Size(thisGui, MinMax, *) {
  global
  
  if (MinMax = -1 || MinMax = 1) ; aottext never uses min/max Gui!
      return
   
  CoordMode("Pixel", "Screen")
  guiMain.GetPos(&guiMainPosX, &guiMainPosY, &guiMainWidth, &guiMainHeight)
  guiMain.GetClientPos(&guiMainClientPosX, &guiMainClientPosY, &guiMainClientWidth, &guiMainClientHeight)

    
  switch guiMainMode {
    case 0:
      ; nmode
      guiMainNModeWidth := guiMainWidth
      guiMainNModeHeight := guiMainHeight
      
      IniWrite guiMainNModeWidth, configFile, "gui", "guiMainNModeWidth"
      IniWrite guiMainNModeHeight, configFile, "gui", "guiMainNModeHeight"
      
      guiMainClientNModeWidth := guiMainClientWidth
      guiMainClientNModeHeight := guiMainClientHeight
      
      IniWrite guiMainClientNModeWidth, configFile, "gui", "guiMainClientNModeWidth"
      IniWrite guiMainClientNModeHeight, configFile, "gui", "guiMainClientNModeHeight"
      
      mainEditNModeWidth := guiMainClientWidth
      mainEditNModeHeight := guiMainClientHeight - paddingBottom
      
      guiMainEdit.Move(,, mainEditNModeWidth, mainEditNModeHeight)
      
      ;guiMainEdit.Move(,, guiMainClientWidth, guiMainClientHeight)
      
    case 1:
      ; vmode
      guiMainVModeWidth := guiMainWidth
      guiMainVModeHeight := guiMainHeight
      
      IniWrite guiMainVModeWidth, configFile, "gui", "guiMainVModeWidth"
      IniWrite guiMainVModeHeight, configFile, "gui", "guiMainVModeHeight"
      
      guiMainClientVModeWidth := guiMainClientWidth
      guiMainClientVModeHeight := guiMainClientHeight

      IniWrite guiMainClientVModeWidth, configFile, "gui", "guiMainClientVModeWidth"
      IniWrite guiMainClientVModeHeight, configFile, "gui", "guiMainClientVModeHeight"

      mainEditVModeWidth := guiMainClientVModeWidth
      mainEditVModeHeight := guiMainClientVModeHeight - paddingBottom

      guiMainEdit.Move(,, mainEditVModeWidth, mainEditVModeHeight)

    case 2:
      ; SMode
      guiMainSModeWidth := guiMainWidth
      guiMainSModeHeight := guiMainHeight
      
      IniWrite guiMainSModeWidth, configFile, "gui", "guiMainSModeWidth"
      IniWrite guiMainSModeHeight, configFile, "gui", "guiMainSModeHeight"
      
      guiMainClientSModeWidth := guiMainClientWidth
      guiMainClientSModeHeight := guiMainClientHeight
      
      IniWrite guiMainClientSModeWidth, configFile, "gui", "guiMainClientSModeWidth"
      IniWrite guiMainClientSModeHeight, configFile, "gui", "guiMainClientSModeHeight"
      
      mainEditSModeWidth := guiMainClientSModeWidth
      mainEditSModeHeight := guiMainClientSModeHeight - paddingBottom

      guiMainEdit.Move(,, mainEditSModeWidth, mainEditSModeHeight)
      
    case 3:
    ; FsMode
      guiMainFsModeWidth := guiMainWidth
      guiMainFsModeHeight := guiMainHeight
      
      IniWrite guiMainFsModeWidth, configFile, "gui", "guiMainFsModeWidth"
      IniWrite guiMainFsModeHeight, configFile, "gui", "guiMainFsModeHeight"
      
      guiMainClientFsModeWidth := guiMainClientWidth
      guiMainClientFsModeHeight := guiMainClientHeight

      IniWrite guiMainClientFsModeWidth, configFile, "gui", "guiMainClientFsModeWidth"
      IniWrite guiMainClientFsModeHeight, configFile, "gui", "guiMainClientFsModeHeight"

      mainEditFsModeWidth := guiMainClientFsModeWidth
      mainEditFsModeHeight := guiMainClientFsModeHeight - paddingBottom

      guiMainEdit.Move(,, mainEditFsModeWidth, mainEditFsModeHeight)
    
    case 4:
    ; hidden
  }
}
;-------------------------------- guiMain_Move --------------------------------
guiMain_Move(){
  global
  local debugMsg1
  
  if (inhibitMoveChange)
    return
    
  guiMain.GetPos(&posX, &posY)
  
  if (posX != 0 && posY != 0){ 
    ; 0 = normal mode, 1 = vertical mode, 2 = SMode mode, 3 = invisible
    switch guiMainMode {
      case 0:
        minPosTop := 0 
        minPosLeft := 150 - (guiMainClientNModeWidth)
      
        guiMainNModePosX := posX
        guiMainNModePosY := posY
        
        checkGuiMainposition()
        
        IniWrite guiMainNModePosX, configFile, "gui", "guiMainNModePosX"
        IniWrite guiMainNModePosY, configFile, "gui", "guiMainNModePosY"
         
      case 1:
        minPosTop := 0
        minPosLeft := 150 - (guiMainClientVModeWidth)
        
        guiMainVModePosX := posX
        guiMainVModePosY := posY
        
        IniWrite guiMainVModePosX, configFile, "gui", "guiMainVModePosX"
        IniWrite guiMainVModePosY, configFile, "gui", "guiMainVModePosY"
      
      case 2:
        minPosTop := 0
        minPosLeft := 150 - (guiMainClientSModeWidth)
        
        guiMainSModePosX := posX
        guiMainSModePosY := posY
        
        IniWrite guiMainSModePosX, configFile, "gui", "guiMainSModePosX"
        IniWrite guiMainSModePosY, configFile, "gui", "guiMainSModePosY"
        
      case 3:
        ;FsMode
        minPosTop := 0
        minPosLeft := 150 - (guiMainClientFsModeWidth)
        
        guiMainFsModePosX := posX
        guiMainFsModePosY := posY
        
        IniWrite guiMainFsModePosX, configFile, "gui", "guiMainFsModePosX"
        IniWrite guiMainFsModePosY, configFile, "gui", "guiMainFsModePosY"
        
      case 4:
        ; invisible, no changes
        
      default:
        ;
    }
  }
}
;-------------------------------- insertDone --------------------------------
insertDone(*){
  global 
  
  guiMainEdit.InsertText(-1," " . Chr(0x2714))
}
;--------------------------------- insertOpen ---------------------------------
insertOpen(*){
  global 
  
  guiMainEdit.InsertText(-1," " . Chr(0x25EF))
}
;-------------------------------- setTextToGuiMainEdit --------------------------------
setTextToGuiMainEdit(t := "ERROR"){
  global
  
  guiMainEdit.Text := t
}
;------------------------------- readLastUsed -------------------------------
readLastUsed(){
  global 
  local file, newContent, savePathLocal
  
  currentFile := getFromAllfiles()
  
  if (currentFile != ""){
    savePathLocal := pathToAbsolut(selectedFolder) . currentFile
    if (FileExist(savePathLocal)){
      file := FileOpen(savePathLocal,"r")
      newContent := file.Read()
      file.Close()
      actualContent := newContent
      guiMainEdit.clearAll()
      setTextToGuiMainEdit(newContent)
      updatecurrentFile()
    } else {
      showHintColored("File " . savePathLocal . " was not found! (Using a new empty folder?)", 6000)
      wheelPosition := 1
    }
  }
}
;--------------------------------- saveUncon ---------------------------------
saveUncon(*){
  global 
  local file, newContent, filename, file, savePathLocal
    
  newContent := guiMainEdit.Text
  
  if (!InStr(newContent, "`n")){
    newContent .= "`n"
  }
  
  if (currentFile = ""){
      saveAsNew()
      return
  }
  
  savePathLocal := pathToAbsolut(selectedFolder) . currentFile
  
  if (FileExist(savePathLocal)){
    file := FileOpen(savePathLocal, "w`n")
  } else {
    saveAsNew()
    return
  }
    
  file := FileOpen(savePathLocal, "w`n")
  
  if (!IsObject(file)){
    MsgBox("ERROR, can't open `"" savePathLocal "`" for writing!")
  } else {
    file.Write(newContent)
    file.Close()
  }
  refreshAllfiles()
}
;------------------------------- saveIfChanged -------------------------------
saveIfChanged(*){
  global 
  local file, newContent, filename, savePathLocal
    
  newContent := guiMainEdit.Text
  
  if (!InStr(newContent, "`n")){
    newContent .= "`n"
  }
  
  if (newContent != actualContent){
  
    filename := FormatTime(A_Now " T8", "'aot'_yyyyMMddhhmmss") . ".txt"
    savePathLocal := pathToAbsolut(selectedFolder) . filename
    
    if (FileExist(savePathLocal)){
      MsgBox("SEVERE ERROR occurred: your realtimeclock has set the wrong time and/or the wrong date, exiting " appname "!")
      ExitApp 1
    }
    
    if (FileExist(savePathLocal)){
      file := FileOpen(savePathLocal, "w`n")
    } else {
      saveAsNew()
      return
    }
    
    if (!IsObject(file)){
      MsgBox("ERROR, can't open `"" savePathLocal "`" for writing!")
    } else {
      file.Write(newContent)
      file.Close()
      actualContent := newContent
    }
    refreshAllfiles()
  }
}
;-------------------------------- saveAsNew --------------------------------
saveAsNew(*){
  global 
  local file, newContent, filename, savePathLocal
  
  newContent := guiMainEdit.Text
  
  if (!InStr(newContent, "`n")){
    newContent .= "`n"
  }

  currentFile := FormatTime(A_Now " T8", "'aot'_yyyyMMddhhmmss") . ".txt"
  
  savePathLocal := pathToAbsolut(selectedFolder) . currentFile
  
  if (FileExist(savePathLocal)){
    MsgBox("SEVERE ERROR occurred: your realtimeclock has set the wrong time and/or the wrong date, exiting " appname "!")
    ExitApp 1
  }

  file := FileOpen(savePathLocal, "w`n" , "UTF-8")
  
  if (!IsObject(file)){
    MsgBox("SEVERE ERROR, can't open `"" savePathLocal "`" for writing!")
    ExitApp 1
  } else {
    file.Write(newContent)
    file.Close()
    
    refreshAllfiles()
    wheelPosition := allfilesMaxCount
    wheelPositionSave()
    updatecurrentFile()
    readFile(pathToAbsolut(selectedFolder) . getFromAllfiles(), getFromAllfiles())
    showHintColored("New file saved: " . currentFile)
  }
}
;-------------------------------- checkFocus --------------------------------
checkFocus(*){
  global 
  local h
 
  if (autosmall){
    h := WinActive("A")
    if (guiMainHwnd != h && guiMainMode = 0){
      SetTimer(checkFocus, 0)
      SModeAction()
    }
  }
}
;--------------------------------- winmerge ---------------------------------
winmerge(n, *){
  global
  local UniqueID, winmergeExe, targetcontrol
  
  targetcontrol := "Edit" . n
  
  winmergeExe := IniRead(configFile, "config", "winmergePath", "C:\Program Files\WinMerge\WinMergeU.exe")
  
  HWND := WinExist("ahk_class WinMergeWindowClassW")
  if (HWND){
    WinActivate
  } else {
    Run winmergeExe
    sleep 3000
    HWND := WinWait("WinMerge",, 3000)
    if (!HWND){
      msgbox(winmergeExe . " not found!")
      return
    }
  }
  
  controlsend "{Ctrl down}o{Ctrl up}",, "ahk_class WinMergeWindowClassW"
  sleep 1500
  controlsend "{Ctrl down}a{Ctrl up}", targetcontrol, "ahk_class WinMergeWindowClassW"
  sleep 1000
  controlsend "{Del}", targetcontrol, "ahk_class WinMergeWindowClassW"
  sleep 500
  controlsend "{text}" . pathToAbsolut(selectedFolder) . currentFile, targetcontrol, "ahk_class WinMergeWindowClassW"
}
;------------------------------ winmergeCompare ------------------------------
winmergeCompare(*){
  global
  local UniqueID, winmergeExe, targetcontrol
  
  targetcontrol := "Button20"
  
  UniqueID := WinExist("WinMerge")
  winmergeExe := IniRead(configFile, "config", "winmergePath", "C:\Program Files\WinMerge\WinMergeU.exe")

  if (!UniqueID){
    Run winmergeExe
    sleep 3000
    send "^o"
    sleep 1000
    UniqueID := WinExist("WinMerge")
  }
  if (!UniqueID){
    msgbox(winmergeExe . " not found!")
    return
  }
  WinActivate "ahk_class WinMergeWindowClassW"
  ControlClick targetcontrol, "ahk_class WinMergeWindowClassW"
}
;----------------------------------------------------------------------------





























