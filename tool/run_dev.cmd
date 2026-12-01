@echo off
REM Windows wrapper around run_dev.ps1.
REM
REM `pwsh` (PowerShell 7) is not installed on every machine, and the default
REM execution policy blocks unsigned scripts. This calls the built-in Windows
REM PowerShell with a scoped bypass:
REM
REM   tool\run_dev.cmd -App customer -Target usb
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_dev.ps1" %*
exit /b %ERRORLEVEL%
