@echo off
setlocal
title LarpCity - Series X (Keyboard + Mouse)
set "LARP_ROOT=%~dp0"
if "%LARP_ROOT:~-1%"=="\" set "LARP_ROOT=%LARP_ROOT:~0,-1%"

if not exist "%LARP_ROOT%\game-dir.txt" (
    echo ERROR: game-dir.txt not found!
    echo Please run 1-Select-Game-Folder.bat first to choose your game folder.
    pause
    exit /b 1
)

rem game-dir.txt is UTF-8 (written by 1-Select-Game-Folder.bat): read it with code page 65001, then restore.
set "LARP_OLD_CP="
for /f "tokens=2 delims=:." %%c in ('chcp') do set /a "LARP_OLD_CP=%%c"
chcp 65001 >nul
set /p "LARP_GAME_DIR="<"%LARP_ROOT%\game-dir.txt"
if defined LARP_OLD_CP chcp %LARP_OLD_CP% >nul
set "LARP_GAME_DIR=%LARP_GAME_DIR:"=%"
if "%LARP_GAME_DIR:~-1%"=="\" set "LARP_GAME_DIR=%LARP_GAME_DIR:~0,-1%"
set "LARP_GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe"

if not exist "%LARP_GAME_EXE%" (
    echo ERROR: game_scarlett_master.exe not found at:
    echo   %LARP_GAME_EXE%
    echo Please re-run 1-Select-Game-Folder.bat and pick the correct folder.
    pause
    exit /b 1
)

if not exist "%LARP_ROOT%\cache" mkdir "%LARP_ROOT%\cache"
if not exist "%LARP_ROOT%\data" mkdir "%LARP_ROOT%\data"
if not exist "%LARP_ROOT%\logs" mkdir "%LARP_ROOT%\logs"
if not exist "%LARP_ROOT%\mods" mkdir "%LARP_ROOT%\mods"

set "LARP_CACHE_DIR=%LARP_ROOT%\cache"
set "LARP_DATA_DIR=%LARP_ROOT%\data"
set "LARP_DLSS_PATH=%LARP_ROOT%\bin\dlss"
set "LARP_FSR_PATH=%LARP_ROOT%\bin\fsr"
set "LARP_SHADER_REPLACE=%LARP_ROOT%\bin\shader-replace"
set "LARP_CONTROLS=mnk"
set "LARP_CONTROLS_INI=%LARP_ROOT%\controls.ini"
set "LARP_PROMPTS=keys"
set "LARP_MOUSE_CAMERA=direct"
set "LARP_KEYBOARD_DRIVING=1"
set "LARP_VEHICLE_AUTO_CENTER=0"
set "LARP_DISPLAY_MODE=borderless"
set "LARP_PRELOAD_THREADS=2"
set "LARP_RT_POSITIONS_MB=256"
set "LARP_COPIES_CARD_MB=128"
set "LARP_TEX_BLOCK_MB=16"
set "LARP_KEEP_DRAWN_PIPELINES=1"
rem The water fix grows the alias pool by about 0.6 GB: these keep ray tracing on and cut the rest.
set "LARP_RT_FAST_TRACE=0"
set "LARP_HEAP_MB=64"
set "LARP_MEM_LOG=0"
rem A new pipeline is not waited for: its draw is left out for one frame.
rem After that the normal wait returns: a second miss can compile on the title thread.
set "LARP_PIPELINE_WAIT_MS=0"
rem Recording threads raised to HIGHEST: the XMA decoder asks Windows for MMCSS
rem "Pro Audio" (24) above them. FxSound goes to CPUs 6-7 (mask 192) below.
set "LARP_OPT_RECORD_PRIORITY=1"
rem Audio: the title's 250 MB audio heap stays in RAM, and the XMA decoder runs at
rem HIGHEST (15), level with those recording threads; it ran at 14 before.
set "LARP_AUDIO_LOCK=1"
set "LARP_XMA_PRIORITY=2"
rem The i7-7700K's 8 logical CPUs: the title's own 5 recording threads and 6 DirectStorage workers.
rem Six is above this PC's default of 4; more workers feed the road faster but share the 8 CPUs.
set "LARP_SUBRENDER_WORKERS=5"
set "LARP_DSTORAGE_WORKERS=6"
rem Weather fix: dynamic weather and season progression instead of one stuck preset.
set "LARP_WEATHER_FIX=1"

echo Starting Larp (Series X, Keyboard + Mouse)...
echo Game:     %LARP_GAME_DIR%
echo Mode:     Keyboard + Mouse (PC key prompts, direct 1:1 mouse, keyboard driving)
echo Data:     %LARP_DATA_DIR%
echo Cache:    %LARP_CACHE_DIR%
echo In-game:  F10 = Settings, F9 = Overlay, F7 = 1st-Person, Alt+Enter = Fullscreen
echo.

pushd "%LARP_ROOT%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$w = Start-Job -ScriptBlock { param($n) for($i = 0; $i -lt 900; $i++){ $p = Get-Process -Name $n -ErrorAction SilentlyContinue; if($p){ try { $p.PriorityClass = 'High' } catch {}; break }; Start-Sleep -Milliseconds 100 }; while($true){ $f = Get-Process -Name FxSound -ErrorAction SilentlyContinue; if($f){ try { $f.ProcessorAffinity = 192 } catch {} }; Start-Sleep -Seconds 5 } } -ArgumentList 'larp'; $log = Join-Path (Join-Path $env:LARP_ROOT 'logs') ('larp-seriesx-kbm-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date)); Write-Host ('Log: ' + $log); & (Join-Path $env:LARP_ROOT 'bin\larp.exe') run $env:LARP_GAME_EXE --console series-x --execute 2>&1 | Tee-Object -LiteralPath $log; Stop-Job $w -ErrorAction SilentlyContinue; Remove-Job $w -Force -ErrorAction SilentlyContinue; exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" pause
exit /b %RC%