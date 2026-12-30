@echo off
rem Vino Aldrin E, 192511481
cd /d "%~dp0"
if not "%~1"=="go" (start "" /max cmd /c ""%~f0" go" & exit /b)
title CSA1412 Assignment 1 Part 2 - Vino Aldrin E - 192511481
powershell -NoProfile -ExecutionPolicy Bypass -File run.ps1
