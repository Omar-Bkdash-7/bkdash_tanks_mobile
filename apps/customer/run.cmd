@echo off
REM Run the customer app on the USB phone from this folder:
REM
REM   .\run.cmd
REM
REM Pass -Target emulator for an emulator, or any other run_dev.ps1 argument.
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\..\tool\run_dev.ps1" -App customer %*
exit /b %ERRORLEVEL%
