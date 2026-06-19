@echo off
chcp 65001 >nul
REM ============================================
REM   Supabase Kit - Korean Friendly Launcher
REM   (Korean UI is inside lib\start.ps1)
REM ============================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0lib\start.ps1"
