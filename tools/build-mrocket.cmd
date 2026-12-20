@echo off
rem AGA demo (68020). Build used by MRocket2's "Build & Run" (DEMOS in MRocket2/.env.local).
rem Assembles and links demo.s like the VS Code task, then cranks it with tools\cranker when present
rem so it fits on a DD floppy (vAmigaWeb boots an exe from a generated floppy).
rem Leaves uae/dh0 and startup-sequence alone. Writes build\mrocket.exe.
setlocal
set "ROOT=%~dp0.."
if "%VASM_DIR%"=="" set "VASM_DIR=C:\dev\vasm"
cd /d "%ROOT%"
if not exist build mkdir build
"%VASM_DIR%\vasmm68k_mot.exe" -m68020 -Fhunk -ldots -quiet -o build\mrocket.o demo.s
if errorlevel 1 exit /b 1
"%VASM_DIR%\vlink.exe" -bamigahunk -Bstatic -o build\mrocket-demo build\mrocket.o
if errorlevel 1 exit /b 1
if exist "%~dp0cranker-0.66_win.exe" (
  "%~dp0cranker-0.66_win.exe" -f build\mrocket-demo -o build\mrocket.exe -d cinema
  if errorlevel 1 exit /b 1
) else (
  copy /y build\mrocket-demo build\mrocket.exe >nul
)
exit /b 0
