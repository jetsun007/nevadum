@echo off
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File "%~dp0Nevadum-settings.ps1" %*
