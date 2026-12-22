@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "CLAUDE=%USERPROFILE%\.local\bin\claude.exe"
if not exist "%CLAUDE%" set "CLAUDE=claude"
"%CLAUDE%" "上朝"
