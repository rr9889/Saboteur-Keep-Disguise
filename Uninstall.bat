@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0KeepDisguise.ps1" uninstall %*
pause
