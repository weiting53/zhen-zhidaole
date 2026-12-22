@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0首輔府\朝堂.ps1" -Say 上朝
