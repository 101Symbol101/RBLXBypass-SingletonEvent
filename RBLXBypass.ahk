; RBLXBypass.ahk
; Automatically opens Process Explorer and filters for "roblox"
; If Process Explorer is not installed, offers to download it

#Requires AutoHotkey v2.0
#SingleInstance Force
SendMode "Input"
SetWorkingDir A_ScriptDir

global ProcessExplorerWindow := ""

; Check if script is running as administrator - REQUIRED
if (!A_IsAdmin) {
    MsgBox("This script must be run as Administrator.`n`nPlease right-click the script and select 'Run as administrator'.`n`nThis is required to launch Process Explorer without UAC prompts.", "Administrator Rights Required", "IconX")
    ExitApp
}

MsgBox("This script will only work on the resolution of 1920x1200. If your resolution is not 1920x1200, the script will not work and you should click the 'X' on this message.")
MsgBox("Please do not click any buttons on your mouse or keyboard until the script is finished. This script may seem to not be working at times, but it is working. All pauses are necessary for the script to work and have been coded. This script has been tested and works on almost all systems. By acknowledging this message, you agree to not click any buttons on your mouse or keyboard until the script is finished.")
IsLowerPaneOpen() {
    global ProcessExplorerWindow
    windowTitle := ProcessExplorerWindow ? ProcessExplorerWindow : "Process Explorer"
    
    try {
        WinGetPos &X, &Y, &Width, &Height, windowTitle
        WinGetClientPos &CX, &CY, &CWidth, &CHeight, windowTitle
    } catch {
        return false
    }
    
    ScreenWidth := A_ScreenWidth
    ScreenHeight := A_ScreenHeight
    refWidth := 1920
    refHeight := 1080
    
    refClientWidth := 1920
    refClientHeight := 1200
    refHandlesX := 37
    refHandlesY := 571
    scaledX := Round(refHandlesX * CWidth / refClientWidth)
    scaledY := Round(refHandlesY * CHeight / refClientHeight)
    
    CoordMode "Pixel", "Window"
    
    try {
        pixelColor := PixelGetColor(scaledX, scaledY, "Window")
        expectedColor := 0x630036
        colorDiff := Abs(pixelColor - expectedColor)
        if (colorDiff < 2000) {
            CoordMode "Pixel", "Screen"
            return true
        }
    } catch {
    }
    
    try {
        paneCheckX := Round(CWidth // 2)
        paneCheckY := Round(CHeight * 0.75)
        pixelColor2 := PixelGetColor(paneCheckX, paneCheckY, "Window")
        if (pixelColor2 != 0xFFFFFF && pixelColor2 != 0xF0F0F0 && pixelColor2 != 0xE8E8E8) {
            CoordMode "Pixel", "Screen"
            return true
        }
    } catch {
    }
    
    CoordMode "Pixel", "Screen"
    
    CoordMode "Pixel", "Window"
    try {
        dividerY := Round(CHeight * 0.65)
        dividerColor1 := PixelGetColor(Round(CWidth * 0.1), dividerY, "Window")
        dividerColor2 := PixelGetColor(Round(CWidth * 0.9), dividerY, "Window")
        if (dividerColor1 == dividerColor2 && dividerColor1 != 0xFFFFFF && dividerColor1 != 0xF0F0F0) {
            CoordMode "Pixel", "Screen"
            return true
        }
    } catch {
    }
    
    CoordMode "Pixel", "Screen"
    
    if (CHeight < ScreenHeight * 0.50) {
        return false
    }
    
    return false
}

; Check if Process Explorer is installed
ProcessExplorerPath := FindProcessExplorer()

if (!ProcessExplorerPath) {
    result := MsgBox("Process Explorer is not installed.`n`nWould you like to download and install it automatically?`n`n(It will be downloaded from Microsoft Sysinternals)", "Process Explorer Not Found", "YesNo")
    
    if (result = "Yes") {
        if (!DownloadProcessExplorer()) {
            MsgBox("Failed to install Process Explorer.`n`nPlease download it manually from:`nhttps://learn.microsoft.com/en-us/sysinternals/downloads/process-explorer", "Error", "IconX")
            ExitApp
        }
        
        ProcessExplorerPath := FindProcessExplorer()
        if (!ProcessExplorerPath) {
            MsgBox("Failed to install Process Explorer.`n`nPlease download it manually from:`nhttps://learn.microsoft.com/en-us/sysinternals/downloads/process-explorer", "Error", "IconX")
            ExitApp
        }
    } else {
        MsgBox("Please install Process Explorer manually from:`nhttps://learn.microsoft.com/en-us/sysinternals/downloads/process-explorer", "Information")
        ExitApp
    }
}

; Check if Process Explorer is already running
ProcessExplorerWindow := "Process Explorer"
if (WinExist("Process Explorer") || WinExist("ahk_exe procexp.exe")) {
    try {
        if (WinExist("Process Explorer")) {
            WinClose "Process Explorer"
        } else if (WinExist("ahk_exe procexp.exe")) {
            WinClose "ahk_exe procexp.exe"
        }
        WinWaitClose("Process Explorer", , 5)
        WinWaitClose("ahk_exe procexp.exe", , 5)
        Sleep 1000
    } catch {
        try {
            ProcessClose "procexp.exe"
            Sleep 2000
        } catch {
        }
    }
}

; Launch Process Explorer
try {
    ProcessExplorerDir := ""
    SplitPath ProcessExplorerPath, , &ProcessExplorerDir
    if (!ProcessExplorerDir) {
        ProcessExplorerDir := A_ScriptDir
    }
    
    Run '"' . ProcessExplorerPath . '" /accepteula', ProcessExplorerDir
} catch as err {
    MsgBox("Failed to launch Process Explorer.`n`nPath: " . ProcessExplorerPath . "`nError: " . err.Message, "Error", "IconX")
    ExitApp
}

if (WinWait("Process Explorer", , 10)) {
    ProcessExplorerWindow := "Process Explorer"
} else {
    if (WinWait("ahk_exe procexp.exe", , 5)) {
        ProcessExplorerWindow := "ahk_exe procexp.exe"
    } else {
        if (WinExist("ahk_exe procexp.exe")) {
            ProcessExplorerWindow := "ahk_exe procexp.exe"
        } else if (WinExist("Process Explorer")) {
            ProcessExplorerWindow := "Process Explorer"
        } else {
            MsgBox("Process Explorer failed to launch within 10 seconds.`n`nPlease check:`n1. Process Explorer is installed correctly`n2. No antivirus is blocking it`n3. Try running Process Explorer manually to verify it works", "Error", "IconX")
            ExitApp
        }
    }
}

if (!ProcessExplorerWindow) {
    MsgBox("Failed to identify Process Explorer window.", "Error", "IconX")
    ExitApp
}

Sleep 1500

; NOTE: Do NOT use Escape - it closes Process Explorer!
Loop 3 {
    if (WinExist("Process Explorer", "License")) {
        Send "{Enter}"
        Sleep 500
    }
    if (WinExist("Process Explorer", "Update")) {
        Send "{Tab}{Enter}"
        Sleep 500
    }
    Sleep 300
}

WinActivate ProcessExplorerWindow
if (!WinWaitActive(ProcessExplorerWindow, , 2)) {
    if (!WinExist(ProcessExplorerWindow)) {
        MsgBox("Process Explorer closed unexpectedly.`n`nThis may be due to:`n1. EULA/license dialog not accepted`n2. Antivirus blocking it`n3. System security policy", "Error", "IconX")
        ExitApp
    }
    MsgBox("Process Explorer window did not become active.`n`nWindow identifier: " . ProcessExplorerWindow, "Warning", "Icon!")
}

if (!WinExist(ProcessExplorerWindow)) {
    MsgBox("Process Explorer closed unexpectedly after launching.`n`nThis may be due to:`n1. Antivirus blocking it`n2. Process Explorer configuration issue`n3. System security policy", "Error", "IconX")
    ExitApp
}

Sleep 2000

if (!WinExist(ProcessExplorerWindow)) {
    MsgBox("Process Explorer closed unexpectedly during initialization.", "Error", "IconX")
    ExitApp
}

; Maximize Process Explorer window
WinActivate ProcessExplorerWindow
WinWaitActive ProcessExplorerWindow, , 5
Sleep 500

Loop 3 {
    WinMaximize ProcessExplorerWindow
    Sleep 500
    WinGetPos &X, &Y, &Width, &Height, ProcessExplorerWindow
    ScreenWidth := A_ScreenWidth
    ScreenHeight := A_ScreenHeight
    if (Width >= ScreenWidth - 10 && Height >= ScreenHeight - 50) {
        break
    }
    Sleep 300
}

WinGetPos &X, &Y, &Width, &Height, ProcessExplorerWindow
ScreenWidth := A_ScreenWidth
ScreenHeight := A_ScreenHeight
if (Width < ScreenWidth - 10 || Height < ScreenHeight - 50) {
    WinMaximize ProcessExplorerWindow
    Sleep 1000
}

WinActivate ProcessExplorerWindow
WinWaitActive ProcessExplorerWindow, , 5
Sleep 500

ScreenWidth := A_ScreenWidth
ScreenHeight := A_ScreenHeight
refWidth := 1920
refHeight := 1080

; Filter for "roblox"
WinActivate ProcessExplorerWindow
WinWaitActive ProcessExplorerWindow, , 2
Sleep 500

WinGetPos &CheckX, &CheckY, &CheckWidth, &CheckHeight, ProcessExplorerWindow
if (CheckWidth < ScreenWidth - 10 || CheckHeight < ScreenHeight - 50) {
    WinMaximize ProcessExplorerWindow
    Sleep 1000
    WinActivate ProcessExplorerWindow
    WinWaitActive ProcessExplorerWindow, , 3
}

try {
    ControlFocus "Edit1", ProcessExplorerWindow
    Sleep 300
} catch {
    CoordMode "Mouse", "Window"
    WinGetClientPos &CX, &CY, &CWidth, &CHeight, ProcessExplorerWindow
    scaledOffset := Round(200 * ScreenWidth / refWidth)
    scaledTop := Round(25 * ScreenHeight / refHeight)
    MouseClick "Left", CWidth - scaledOffset, scaledTop
    Sleep 300
    CoordMode "Mouse", "Screen"
}

Send "^a"
Sleep 150
Send "roblox"
Sleep 300
Send "{Enter}"
Sleep 500

; Check if RobloxPlayerBeta.exe is running
if (!ProcessExist("RobloxPlayerBeta.exe")) {
    MsgBox("No Roblox open, please open a Roblox game with the Web Version of Roblox.", "Roblox Not Found", "Iconi")
} else {
    WinActivate ProcessExplorerWindow
    WinWaitActive ProcessExplorerWindow, , 2
    Sleep 500
    
    WinGetPos &VerifyX, &VerifyY, &VerifyWidth, &VerifyHeight, ProcessExplorerWindow
    if (VerifyWidth < ScreenWidth - 10 || VerifyHeight < ScreenHeight - 50) {
        WinMaximize ProcessExplorerWindow
        Sleep 1000
        WinActivate ProcessExplorerWindow
        WinWaitActive ProcessExplorerWindow, , 3
    }
    
    CoordMode "Mouse", "Window"
    WinGetClientPos &CX, &CY, &CWidth, &CHeight, ProcessExplorerWindow
    MouseClick "Left", CWidth // 2, CHeight * 0.25
    Sleep 400
    CoordMode "Mouse", "Screen"
    
    Send "{Home}"
    Sleep 300
    Send "{Space}"
    Sleep 300
    refClientHeightForRow := 1080
    firstRowY := Round(80 * CHeight / refClientHeightForRow)
    CoordMode "Mouse", "Window"
    WinGetClientPos &CX, &CY, &CWidth, &CHeight, ProcessExplorerWindow
    MouseClick "Left", CWidth // 2, firstRowY
    Sleep 800
    CoordMode "Mouse", "Screen"
    
    Sleep 500
    
    paneOpen := false
    Loop 3 {
        if (IsLowerPaneOpen()) {
            paneOpen := true
            break
        }
        Sleep 200
    }
    
    ; Start of opening sequence for the bottom pane
    if (!paneOpen) {
        Send "!v"
        Sleep 600
        Loop 7 {
            Send "{Down}"
            Sleep 80
        }
        Sleep 400
        Send "{Enter}"
        Sleep 1000
    ; End of opening sequence for the bottom pane
    } else {
        Sleep 300
    }
    
    WinGetPos &CheckX2, &CheckY2, &CheckWidth2, &CheckHeight2, ProcessExplorerWindow
    if (CheckWidth2 < ScreenWidth - 10 || CheckHeight2 < ScreenHeight - 50) {
        WinMaximize ProcessExplorerWindow
        Sleep 1000
        WinActivate ProcessExplorerWindow
        WinWaitActive ProcessExplorerWindow, , 3
    }
    
    CoordMode "Mouse", "Window"
    WinGetClientPos &CX, &CY, &CWidth, &CHeight, ProcessExplorerWindow
    refClientHeightForRow := 1080
    firstRowY := Round(80 * CHeight / refClientHeightForRow)
    MouseClick "Left", CWidth // 2, firstRowY
    Sleep 500
    CoordMode "Mouse", "Screen"
    
    ; Click on Handles tab
    CoordMode "Mouse", "Window"
    WinGetClientPos &CX, &CY, &CWidth, &CHeight, ProcessExplorerWindow
    refClientWidth := 1920
    refClientHeight := 1200
    refHandlesX := 37
    refHandlesY := 680
    scaledHandlesX := Round(refHandlesX * CWidth / refClientWidth)
    scaledHandlesY := Round(refHandlesY * CHeight / refClientHeight)
    MouseClick "Left", scaledHandlesX, scaledHandlesY, 1
    Sleep 800
    CoordMode "Mouse", "Screen"
    
    Sleep 1500
    MouseMove(364, 750)
    Sleep(1000)
    MouseClick("Right")
    Sleep(1000)
    MouseMove(386, 769, 3)
    Sleep(1000)
    Click("Left")
}
Sleep(1000)
MsgBox("This script has finished. After you click OK on this message, you can choose either yes or no to close the Roblox handle selecteed which allows multiple accounts to be opened. You are free to close this message.")
; Function to find Process Explorer installation
FindProcessExplorer() {
    try {
        LocalAppData := EnvGet("LOCALAPPDATA")
    } catch {
        LocalAppData := ""
    }
    
    CommonPaths := [
        A_ProgramFiles "\SysinternalsSuite\procexp.exe",
        A_ProgramFiles "\Sysinternals\procexp.exe",
        A_ProgramFiles "\Process Explorer\procexp.exe",
        A_AppData "\SysinternalsSuite\procexp.exe",
        A_ScriptDir "\procexp.exe",
        A_ScriptDir "\SysinternalsSuite\procexp.exe",
        A_ScriptDir "\Process Explorer\procexp.exe"
    ]
    
    if (LocalAppData) {
        CommonPaths.Push(LocalAppData "\SysinternalsSuite\procexp.exe")
    }
    
    for index, path in CommonPaths {
        if (FileExist(path)) {
            return path
        }
    }
    
    tempFile := A_Temp "\procexp_path.txt"
    try {
        RunWait A_ComSpec . ' /c where procexp.exe > "' . tempFile . '"', , "Hide"
        if (FileExist(tempFile)) {
            path := Trim(FileRead(tempFile))
            FileDelete tempFile
            if (path && FileExist(path)) {
                return path
            }
        }
    } catch {
    }
    
    return ""
}

; Function to download Process Explorer
DownloadProcessExplorer() {
    SysinternalsPath := A_ScriptDir "\SysinternalsSuite"
    if (!DirExist(SysinternalsPath)) {
        DirCreate SysinternalsPath
    }
    
    DownloadURL := "https://download.sysinternals.com/files/ProcessExplorer.zip"
    ZipPath := SysinternalsPath "\ProcessExplorer.zip"
    ExePath := SysinternalsPath "\procexp.exe"
    
    if (FileExist(ExePath)) {
        return true
    }
    
    ToolTip("Downloading Process Explorer... Please wait.", A_ScreenWidth // 2, A_ScreenHeight // 2)
    
    try {
        singleQuote := Chr(39)
        psCommand := '$ProgressPreference = ' . singleQuote . singleQuote . 'SilentlyContinue' . singleQuote . singleQuote . '; Invoke-WebRequest -Uri ' . singleQuote
        psCommand .= DownloadURL
        psCommand .= singleQuote
        psCommand .= ' -OutFile ' . singleQuote
        psCommand .= ZipPath
        psCommand .= singleQuote
        psCommand .= ' -UseBasicParsing'
        fullCommand := 'powershell.exe -Command "' . psCommand . '"'
        RunWait fullCommand, , "Hide"
        
        if (!FileExist(ZipPath)) {
            try {
                Download DownloadURL, ZipPath
            } catch {
                ToolTip()
                MsgBox("Failed to download Process Explorer.`n`nPlease download manually from:`nhttps://learn.microsoft.com/en-us/sysinternals/downloads/process-explorer", "Error", "IconX")
                return false
            }
        }
        
        if (!FileExist(ZipPath)) {
            ToolTip()
            MsgBox("Failed to download Process Explorer.`n`nPlease download manually from:`nhttps://learn.microsoft.com/en-us/sysinternals/downloads/process-explorer", "Error", "IconX")
            return false
        }
        
        ToolTip("Extracting Process Explorer...", A_ScreenWidth // 2, A_ScreenHeight // 2)
        singleQuote := Chr(39)
        psExtractCommand := 'Expand-Archive -Path ' . singleQuote
        psExtractCommand .= ZipPath
        psExtractCommand .= singleQuote
        psExtractCommand .= ' -DestinationPath ' . singleQuote
        psExtractCommand .= SysinternalsPath
        psExtractCommand .= singleQuote
        psExtractCommand .= ' -Force'
        fullExtractCommand := 'powershell.exe -Command "' . psExtractCommand . '"'
        RunWait fullExtractCommand, , "Hide"
        
        try {
            FileDelete ZipPath
        } catch {
        }
        
        if (FileExist(ExePath)) {
            ToolTip("Process Explorer has been downloaded and installed successfully!", A_ScreenWidth // 2, A_ScreenHeight // 2)
            Sleep 2000
            ToolTip()
            return true
        } else {
            Loop Files, SysinternalsPath "\*\procexp.exe", "R" {
                try {
                    FileMove A_LoopFilePath, ExePath
                    if (FileExist(ExePath)) {
                        ToolTip("Process Explorer has been downloaded and installed successfully!", A_ScreenWidth // 2, A_ScreenHeight // 2)
                        Sleep 2000
                        ToolTip()
                        return true
                    }
                } catch {
                }
            }
            
            ToolTip()
            MsgBox("Failed to extract Process Explorer.`n`nPlease extract manually from:`n" ZipPath, "Error", "IconX")
            return false
        }
    } catch as err {
        MsgBox("An error occurred while downloading Process Explorer.`n`nPlease download manually from:`nhttps://learn.microsoft.com/en-us/sysinternals/downloads/process-explorer`n`nError: " err.Message, "Error", "IconX")
        return false
    }
}
