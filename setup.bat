@echo off
setlocal enabledelayedexpansion
title Cinematic Glass Setup

echo ==================================================
echo         Cinematic Glass MPV Setup Script
echo ==================================================
echo.

:: Detect if running next to mpv.exe
if exist "%~dp0mpv.exe" (
    echo [1/3] mpv.exe detected in the current directory.
    echo       Setting up Portable Configuration...
    
    :: Create portable_config directory
    if not exist "%~dp0portable_config" mkdir "%~dp0portable_config"
    
    :: Copy folders and files
    echo [2/3] Copying files to portable_config...
    xcopy "%~dp0fonts" "%~dp0portable_config\fonts" /E /I /Y /Q >nul
    xcopy "%~dp0script-opts" "%~dp0portable_config\script-opts" /E /I /Y /Q >nul
    xcopy "%~dp0scripts" "%~dp0portable_config\scripts" /E /I /Y /Q >nul
    xcopy "%~dp0shaders" "%~dp0portable_config\shaders" /E /I /Y /Q >nul
    copy "%~dp0mpv.conf" "%~dp0portable_config\mpv.conf" /Y >nul
    copy "%~dp0input.conf" "%~dp0portable_config\input.conf" /Y >nul
    copy "%~dp0profiles.conf" "%~dp0portable_config\profiles.conf" /Y >nul
    
    echo [3/3] Portable configuration setup completed successfully!
    echo.
    goto done
)

:: Detect if running in a subfolder of an mpv directory (e.g. cloned into a subfolder next to mpv.exe)
if exist "%~dp0..\mpv.exe" (
    echo [1/3] mpv.exe detected in the parent directory.
    echo       Setting up Portable Configuration in parent directory...
    
    if not exist "%~dp0..\portable_config" mkdir "%~dp0..\portable_config"
    
    echo [2/3] Copying files...
    xcopy "%~dp0fonts" "%~dp0..\portable_config\fonts" /E /I /Y /Q >nul
    xcopy "%~dp0script-opts" "%~dp0..\portable_config\script-opts" /E /I /Y /Q >nul
    xcopy "%~dp0scripts" "%~dp0..\portable_config\scripts" /E /I /Y /Q >nul
    xcopy "%~dp0shaders" "%~dp0..\portable_config\shaders" /E /I /Y /Q >nul
    copy "%~dp0mpv.conf" "%~dp0..\portable_config\mpv.conf" /Y >nul
    copy "%~dp0input.conf" "%~dp0..\portable_config\input.conf" /Y >nul
    copy "%~dp0profiles.conf" "%~dp0..\portable_config\profiles.conf" /Y >nul
    
    echo [3/3] Portable configuration setup completed successfully!
    echo.
    goto done
)

:: Otherwise, install to AppData (Global Configuration)
echo [1/3] Setting up Global Configuration under AppData...
set "APPDATA_MPV=%APPDATA%\mpv"
if not exist "%APPDATA_MPV%" mkdir "%APPDATA_MPV%"

echo [2/3] Copying files to %APPDATA_MPV%...
xcopy "%~dp0fonts" "%APPDATA_MPV%\fonts" /E /I /Y /Q >nul
xcopy "%~dp0script-opts" "%APPDATA_MPV%\script-opts" /E /I /Y /Q >nul
xcopy "%~dp0scripts" "%APPDATA_MPV%\scripts" /E /I /Y /Q >nul
xcopy "%~dp0shaders" "%APPDATA_MPV%\shaders" /E /I /Y /Q >nul
copy "%~dp0mpv.conf" "%APPDATA_MPV%\mpv.conf" /Y >nul
copy "%~dp0input.conf" "%APPDATA_MPV%\input.conf" /Y >nul
copy "%~dp0profiles.conf" "%APPDATA_MPV%\profiles.conf" /Y >nul

echo [3/3] Global configuration setup completed successfully!
echo.

:done
echo Setup finished! You can now launch mpv to enjoy Cinematic Glass.
echo.
pause
