@echo off
REM Windows one-click installer: double-click, or run "install.cmd" (add -Uninstall to remove).
REM Uses PowerShell 7 (pwsh) if present, otherwise the built-in Windows PowerShell 5.1.
setlocal
set "SCRIPT=%~dp0install\install-global.ps1"
where pwsh >nul 2>nul
if %ERRORLEVEL%==0 (
  pwsh -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" %*
)
echo.
pause
