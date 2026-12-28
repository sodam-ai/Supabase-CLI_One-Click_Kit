@echo off
rem A same-named file lying next to the kit must never run in place of a real tool.
set "NoDefaultCurrentDirectoryInExePath=1"
chcp 65001 >nul
if /i "%~1"=="--classic" goto :KIT_CLASSIC_RUN
if defined KIT_CLASSIC goto :KIT_CLASSIC_RUN
if defined KIT_FROM_START goto :KIT_CLASSIC_RUN
if not exist "%~dp0lib\dash_launch.ps1" goto :KIT_CLASSIC_RUN
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\dash_launch.ps1" -Screen home
if not errorlevel 1 exit /b 0
:KIT_CLASSIC_RUN
set "KIT_CLASSIC=1"
if exist "%~dp0lib\start.ps1" goto :KIT_RUN
echo.
echo   압축을 먼저 풀어 주세요. lib 폴더를 찾을 수 없습니다.
echo   ZIP 파일을 마우스 오른쪽 버튼으로 눌러 압축 풀기를 한 뒤,
echo   풀린 폴더에서 다시 실행하세요.
pause
exit /b 1
:KIT_RUN
REM ============================================
REM   Supabase Kit - Korean Friendly Launcher
REM   (Korean UI is inside lib\start.ps1)
REM ============================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\start.ps1"
