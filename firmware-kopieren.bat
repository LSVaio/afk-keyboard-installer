@echo off
rem Startet firmware-kopieren.ps1 ohne Aenderung der PowerShell-Sicherheitseinstellungen
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0firmware-kopieren.ps1"
