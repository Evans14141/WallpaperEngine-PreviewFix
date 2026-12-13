@echo off
chcp 936 >nul
title 小红车预览图还原为旧版
setlocal
set "PS1=%~dp0we-preview-restore.ps1"

if not exist "%PS1%" (
    echo.
    echo 找不到脚本文件: %PS1%
    echo 请确认 we-preview-restore.ps1 与本批处理放在同一目录。
    echo.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" %*

echo.
pause
endlocal