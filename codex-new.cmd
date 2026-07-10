 @echo off
 setlocal

 if "%~2"=="" (
     echo Usage: codex-new ^<type^> ^<name^>
     echo Example: codex-new web blog
     exit /b 1
 )

 set TYPE=%~1
 set NAME=%~2
 set ROOT=C:\Users\Administrator\Workspace
 set PROJECT=%ROOT%\%TYPE%-%NAME%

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
