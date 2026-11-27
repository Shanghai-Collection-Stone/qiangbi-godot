@echo off
rem Export the Windows terminal build and zip it. See export.ps1 for details.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0export.ps1" %*
pause
