@echo off
setlocal

set "BIN_DIR=C:\Users\Administrator\bin"

if not exist "%BIN_DIR%" mkdir "%BIN_DIR%"

copy "C:\Users\Administrator\Workspace\codex-new.cmd" "%BIN_DIR%\codex-new.cmd" >nul
if errorlevel 1 (
    echo Failed to copy codex-new.cmd
    exit /b 1
)

copy "C:\Users\Administrator\Workspace\codex-create.cmd" "%BIN_DIR%\codex-create.cmd" >nul
if errorlevel 1 (
    echo Failed to copy codex-create.cmd
    exit /b 1
)

copy "C:\Users\Administrator\Workspace\codex-remove.cmd" "%BIN_DIR%\codex-remove.cmd" >nul
if errorlevel 1 (
    echo Failed to copy codex-remove.cmd
    exit /b 1
)

copy "C:\Users\Administrator\Workspace\codex-session.cmd" "%BIN_DIR%\codex-session.cmd" >nul
if errorlevel 1 (
    echo Failed to copy codex-session.cmd
    exit /b 1
)

copy "C:\Users\Administrator\Workspace\codex-project.cmd" "%BIN_DIR%\codex-project.cmd" >nul
if errorlevel 1 (
    echo Failed to copy codex-project.cmd
    exit /b 1
)

copy "C:\Users\Administrator\Workspace\codex-project-helper.ps1" "%BIN_DIR%\codex-project-helper.ps1" >nul
if errorlevel 1 (
    echo Failed to copy codex-project-helper.ps1
    exit /b 1
)
for /f "tokens=2*" %%a in ('reg query HKCU\Environment /v PATH 2^>nul') do set CURRENT_PATH=%%b

echo %CURRENT_PATH% | find /i "%BIN_DIR%" >nul
if errorlevel 1 (
    setx PATH "%CURRENT_PATH%;%BIN_DIR%"
    echo Added %BIN_DIR% to PATH
) else (
    echo %BIN_DIR% already in PATH
)

echo.
echo Global commands installed:
echo   codex-new ^<type^> ^<name^>    - Create project and start Codex
echo   codex-create ^<name^>          - Quick create (default exp type)
echo   codex-remove ^<type^> ^<name^>  - Delete project and clean sessions
echo   codex-session list             - List all sessions with CWD info
echo   codex-project list             - List standardized Workspace projects
echo.
echo Restart your terminal to use the new commands.

endlocal
