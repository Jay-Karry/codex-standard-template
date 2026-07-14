@echo off
setlocal

if /I "%~1"=="--help" goto usage
if /I "%~1"=="-h" goto usage
if "%~2"=="" goto usage
if not "%~3"=="" goto usage

set "TYPE=%~1"
if /I "%TYPE%"=="web" goto valid_type
if /I "%TYPE%"=="api" goto valid_type
if /I "%TYPE%"=="tool" goto valid_type
if /I "%TYPE%"=="ai" goto valid_type
if /I "%TYPE%"=="exp" goto valid_type
if /I "%TYPE%"=="docs" goto valid_type
echo Invalid type: %TYPE%
goto usage_error

:usage
echo Usage: codex-new ^<type^> ^<name^>
echo Example: codex-new exp gateway-life
exit /b 1

:usage_error
echo Usage: codex-new ^<type^> ^<name^>
echo Valid types: web, api, tool, ai, exp, docs
exit /b 1

:valid_type
set "NAME=%~2"
set "NAME=%NAME:_=-%"
set "ROOT=C:\Users\Administrator\Workspace"
set "PROJECT=%ROOT%\%TYPE%-%NAME%"

if not exist "%PROJECT%\AGENTS.md" (
    echo Creating project %TYPE%-%NAME%...
    powershell -ExecutionPolicy Bypass -File "%ROOT%\new-project.ps1" -Name "%NAME%" -Type "%TYPE%"
    if errorlevel 1 exit /b 1
) else (
    echo Project already exists: %PROJECT%
)

echo Starting Codex in %PROJECT%...
codex --dangerously-bypass-approvals-and-sandbox -C "%PROJECT%"

endlocal
