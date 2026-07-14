@echo off
setlocal

if /I "%~1"=="--help" goto usage
if /I "%~1"=="-h" goto usage
if "%~1"=="" goto usage
if not "%~3"=="" goto usage

if "%~2"=="" goto run_default

set "TYPE=%~1"
if /I "%TYPE%"=="web" goto run_typed
if /I "%TYPE%"=="api" goto run_typed
if /I "%TYPE%"=="tool" goto run_typed
if /I "%TYPE%"=="ai" goto run_typed
if /I "%TYPE%"=="exp" goto run_typed
if /I "%TYPE%"=="docs" goto run_typed
echo Invalid type: %TYPE%
goto usage_error

:usage
echo Usage: codex-create ^<name^>
echo Usage: codex-create ^<type^> ^<name^>
echo Example: codex-create gateway-life
exit /b 1

:usage_error
echo Usage: codex-create ^<name^>
echo Usage: codex-create ^<type^> ^<name^>
echo Valid types: web, api, tool, ai, exp, docs
exit /b 1

:run_typed
call "%~dp0codex-new.cmd" "%~1" "%~2"
exit /b %errorlevel%

:run_default
call "%~dp0codex-new.cmd" exp "%~1"
exit /b %errorlevel%

endlocal
