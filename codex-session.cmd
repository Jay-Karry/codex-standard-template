@echo off
setlocal

if "%1"=="" goto usage
if /I "%1"=="--help" goto usage
if /I "%1"=="-h" goto usage

set SCRIPT_DIR=%~dp0
python "%SCRIPT_DIR%codex_sessions.py" %*
exit /b %errorlevel%

:usage
echo Usage: codex-session list [--after YYYY-MM-DD]
echo        codex-session delete SESSION_ID
echo        codex-session delete-before YYYY-MM-DD
echo        codex-session delete-all
echo.
echo Examples:
echo   codex-session list
echo   codex-session list --after 2026-07-09
echo   codex-session delete 019f40d0-a300-79b0-bdf6
echo   codex-session delete-before 2026-07-09
echo   codex-session delete-all
exit /b 1

endlocal
