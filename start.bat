@echo off
:: Check if running as administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    :: Already running as admin, execute the script
    cd /d "%~dp0"
    if exist "%~dp0RBLXBypass.ahk" (
        start "" "%~dp0RBLXBypass.ahk"
    ) else (
        echo Error: RBLXBypass.ahk not found in the script directory.
        pause
    )
) else (
    :: Not running as admin, elevate and restart
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
)

