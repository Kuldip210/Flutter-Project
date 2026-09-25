@echo off
echo ====================================================
echo Starting Smart Agriculture Flutter Application...
echo ====================================================
echo.
echo Choose your target device:
echo 1. Windows Desktop (Fastest)
echo 2. Chrome Web Browser
echo 3. Android Emulator
echo.
set /p choice="Enter choice (1, 2, or 3) [Default: 1]: "

if "%choice%"=="2" (
    echo Launching on Chrome...
    flutter run -d chrome
) else if "%choice%"=="3" (
    echo Launching on Android Emulator...
    flutter run
) else (
    echo Launching on Windows Desktop...
    flutter run -d windows
)
pause
