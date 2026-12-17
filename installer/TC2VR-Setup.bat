@echo off
rem tc2vr (The Crew 2 VR) -- install / uninstall.
rem
rem Finds The Crew 2 (Steam, Ubisoft Connect or Epic), or asks for its folder,
rem and copies the mod (dinput8.dll and openxr_loader.dll, which must sit next
rem to this file) into it. Run it again once the mod is installed to update or
rem uninstall.
rem
rem   TC2VR-Setup.bat               interactive
rem   TC2VR-Setup.bat "<folder>"    use this game folder (or drop the folder
rem                                 onto this file in Explorer)
rem   TC2VR-Setup.bat /detect       only print the game folder it found
rem
rem TC2VR_NO_DETECT=1 skips the automatic search (for testing the manual path).

rem Delayed expansion stays off so folder names with ! work. Paths are shown
rem through FOR variables, so & ( ) in them are safe too.
setlocal EnableExtensions DisableDelayedExpansion
title tc2vr - The Crew 2 VR - Setup

set "EXE=TheCrew2.exe"
set "GAMENAME=The Crew 2"
set "STEAMAPPID=646910"
set "MARKER=tc2vr.installed"
set "SYS=%SystemRoot%\System32"

echo.
echo   tc2vr - The Crew 2 VR
echo   =====================
echo.

rem --- the mod's files, next to this file
set "SRCDIR=%~dp0"
if not exist "%SRCDIR%dinput8.dll" (
    echo   dinput8.dll is missing. It has to be in the same folder as this file.
    goto :fail
)
set "HAVE_LOADER=1"
if not exist "%SRCDIR%openxr_loader.dll" (
    set "HAVE_LOADER="
    echo   Note: openxr_loader.dll is not next to this file. The mod still works
    echo   without it by loading your OpenXR runtime directly, but the bundled
    echo   loader is the tested setup.
    echo.
)

rem --- find the game
set "GAMEDIR="
set "MODE="
set "DECLINED="
set "ARG=%~1"
if /i "%ARG%"=="/detect" set "MODE=detect"
if not defined MODE if defined ARG (set "TRY=%ARG%" & call :try_folder)
if not defined GAMEDIR if not defined TC2VR_NO_DETECT call :find_game
if "%MODE%"=="detect" goto :detect_only
if not defined GAMEDIR goto :ask
echo   Found %GAMENAME% in:
for %%G in ("%GAMEDIR%") do echo     %%~G
echo.
"%SYS%\choice.exe" /c YN /n /m "  Use this folder? [Y/N] "
if errorlevel 2 (set "GAMEDIR=" & set "DECLINED=1")
echo.
:ask
if not defined GAMEDIR call :ask_folder
if not defined GAMEDIR goto :cancelled

rem --- the game must not be running: its files are in use
"%SYS%\tasklist.exe" /fi "imagename eq %EXE%" 2>nul | "%SYS%\find.exe" /i "%EXE%" >nul
if not errorlevel 1 (
    echo   %GAMENAME% is running. Close the game and run this again.
    goto :fail
)

if exist "%GAMEDIR%\%MARKER%" goto :already_installed
goto :install

:detect_only
if defined GAMEDIR (for %%G in ("%GAMEDIR%") do echo   Found: %%~G) else echo   Not found.
exit /b 0

rem ==========================================================================
:already_installed
echo   tc2vr is already installed in this folder.
echo.
"%SYS%\choice.exe" /c URC /n /m "  [U]ninstall, [R]einstall / update, or [C]ancel? "
if errorlevel 3 goto :cancelled
if errorlevel 2 goto :install
goto :uninstall

rem ==========================================================================
:install
rem A dinput8.dll or openxr_loader.dll that was there before (another mod):
rem keep it under another name and put it back on uninstall.
call :keep_original dinput8.dll
if defined HAVE_LOADER call :keep_original openxr_loader.dll

copy /y "%SRCDIR%dinput8.dll" "%GAMEDIR%\dinput8.dll" >nul
if errorlevel 1 goto :copy_failed
if defined HAVE_LOADER (
    copy /y "%SRCDIR%openxr_loader.dll" "%GAMEDIR%\openxr_loader.dll" >nul
    if errorlevel 1 goto :copy_failed
)
> "%GAMEDIR%\%MARKER%" echo tc2vr. Installed %DATE% %TIME%. Run TC2VR-Setup.bat again to uninstall.
if errorlevel 1 goto :copy_failed

echo   Installed.
echo.
echo   How to use it:
echo     - Connect your headset and make sure its OpenXR runtime is active
echo       (SteamVR, Oculus / Meta, WMR, ...), then start %GAMENAME% as usual.
echo     - Play in offline mode.
echo     - While driving you see the game in stereo and can look around.
echo       Menus, pause and loading screens appear on a curved screen.
echo     - F10 toggles the desktop mirror. F9 saves screenshots of each eye.
echo     - The mod writes tc2vr.log in the game folder. If it says
echo       "unsupported TheCrew2.exe build", the mod does not support this
echo       version of the game yet and stays inactive.
goto :done

:copy_failed
echo   Could not copy the mod into the game folder.
echo   If the game is installed under Program Files, right-click this file and
echo   choose "Run as administrator".
goto :fail

rem ==========================================================================
:uninstall
echo.
for %%F in (dinput8.dll openxr_loader.dll) do (
    if exist "%GAMEDIR%\%%F" del /q "%GAMEDIR%\%%F" >nul 2>&1
    if exist "%GAMEDIR%\%%F" (
        echo   Could not remove %%F from the game folder.
        goto :fail
    )
    if exist "%GAMEDIR%\%%F.tc2vr-original" (
        move /y "%GAMEDIR%\%%F.tc2vr-original" "%GAMEDIR%\%%F" >nul
        echo   Put back the %%F that was there before tc2vr.
    )
)
for %%F in ("%MARKER%" "tc2vr.log" "tc2vr_dump.trigger") do (
    if exist "%GAMEDIR%\%%~F" del /q "%GAMEDIR%\%%~F" >nul 2>&1
)
echo   tc2vr has been removed.
if exist "%GAMEDIR%\tc2vr_*.bmp" (
    echo   Screenshots you saved with F9 are still in the game folder ^(tc2vr_*.bmp^).
)
goto :done

rem ==========================================================================
:keep_original
rem %1 = file name. Only a file that is not ours (no marker yet) is kept.
if exist "%GAMEDIR%\%~1" if not exist "%GAMEDIR%\%MARKER%" if not exist "%GAMEDIR%\%~1.tc2vr-original" (
    echo   Keeping the %~1 that was already there as %~1.tc2vr-original
    move /y "%GAMEDIR%\%~1" "%GAMEDIR%\%~1.tc2vr-original" >nul
)
exit /b

rem ==========================================================================
:find_game
call :find_steam
if not defined GAMEDIR call :find_ubisoft
if not defined GAMEDIR call :find_epic
exit /b

:find_steam
rem Steam records the install folder of every game it installed.
for %%K in ("HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App %STEAMAPPID%" "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App %STEAMAPPID%") do (
    if not defined GAMEDIR for /f "tokens=2,*" %%A in ('%SYS%\reg.exe query %%K /v InstallLocation 2^>nul ^| %SYS%\find.exe /i "InstallLocation"') do (set "TRY=%%B" & call :try_folder)
)
if defined GAMEDIR exit /b
rem Otherwise Steam's own folder and every library it knows about.
set "STEAM="
for /f "tokens=2,*" %%A in ('%SYS%\reg.exe query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul ^| %SYS%\find.exe /i "SteamPath"') do set "STEAM=%%B"
if not defined STEAM for /f "tokens=2,*" %%A in ('%SYS%\reg.exe query "HKLM\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul ^| %SYS%\find.exe /i "InstallPath"') do set "STEAM=%%B"
if not defined STEAM exit /b
set "STEAM=%STEAM:/=\%"
set "TRY=%STEAM%\steamapps\common\%GAMENAME%"
call :try_folder
if defined GAMEDIR exit /b
set "VDF=%STEAM%\steamapps\libraryfolders.vdf"
if not exist "%VDF%" exit /b
rem Lines look like:    "path"    "G:\\SteamLibrary"
for /f usebackq^ tokens^=2^,4^ delims^=^" %%A in ("%VDF%") do (
    if /i "%%A"=="path" if not defined GAMEDIR (set "TRY=%%B\steamapps\common\%GAMENAME%" & call :try_escaped)
)
exit /b

:find_ubisoft
rem Ubisoft Connect: one key per installed game, each with an InstallDir.
for /f "tokens=2,*" %%A in ('%SYS%\reg.exe query "HKLM\SOFTWARE\WOW6432Node\Ubisoft\Launcher\Installs" /s /v InstallDir 2^>nul ^| %SYS%\find.exe /i "InstallDir"') do (
    if not defined GAMEDIR (set "TRY=%%B" & call :try_folder)
)
exit /b

:find_epic
rem Epic: one .item file (JSON) per installed game, with "InstallLocation".
set "EPIC=%ProgramData%\Epic\EpicGamesLauncher\Data\Manifests"
if not exist "%EPIC%\*.item" exit /b
for %%M in ("%EPIC%\*.item") do (
    if not defined GAMEDIR for /f usebackq^ tokens^=2^,4^ delims^=^" %%A in ("%%~M") do (
        if /i "%%A"=="InstallLocation" if not defined GAMEDIR (set "TRY=%%B" & call :try_escaped)
    )
)
exit /b

:try_escaped
rem TRY as written in a .vdf or JSON file, with every \ doubled.
set "TRY=%TRY:\\=\%"
goto :try_folder

:try_folder
rem TRY = a folder, or the exe itself. Sets GAMEDIR if the game is there.
rem TRY is passed in a variable, not as an argument, so CALL cannot mangle
rem ^ or % in the path.
if not defined TRY exit /b
set "TRY=%TRY:"=%"
if not defined TRY exit /b
set "TRY=%TRY:/=\%"
for %%F in ("%TRY%") do if /i "%%~nxF"=="%EXE%" set "TRY=%%~dpF"
if "%TRY:~-1%"=="\" set "TRY=%TRY:~0,-1%"
if not defined TRY exit /b
rem "\." makes a drive root (G:) come out as G:\ and not the current folder.
if exist "%TRY%\%EXE%" for %%F in ("%TRY%\.") do set "GAMEDIR=%%~fF"
exit /b

rem ==========================================================================
:ask_folder
if not defined DECLINED echo   Could not find %GAMENAME% automatically.
if not defined DECLINED echo.
echo   Drag the game folder (the one that contains %EXE%) onto this
echo   window and press Enter. Press Enter on its own to cancel.
echo.
:ask_again
set "INPUT="
set /p "INPUT=  > "
if not defined INPUT exit /b
set "INPUT=%INPUT:"=%"
if not defined INPUT exit /b
set "TRY=%INPUT%"
call :try_folder
if not defined GAMEDIR goto :ask_bad
echo.
for %%G in ("%GAMEDIR%") do echo   Using: %%~G
echo.
exit /b
:ask_bad
echo   %EXE% is not in that folder. Try again, or press Enter to cancel.
goto :ask_again

rem ==========================================================================
:cancelled
echo.
echo   Nothing was changed.
goto :done

:fail
echo.
echo   Setup did not complete.
echo.
if not defined TC2VR_NO_PAUSE pause
exit /b 1

:done
echo.
if not defined TC2VR_NO_PAUSE pause
exit /b 0
