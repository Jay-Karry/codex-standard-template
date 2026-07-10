 @echo off
 setlocal

 if "%~2"=="" (
     set "PROJECT=%~1"
 ) else (
     set "PROJECT=%~1-%~2"
 )

 set "WORKSPACE=C:\Users\Administrator\Workspace"

 echo Deleting %PROJECT% from %WORKSPACE%...
 powershell -ExecutionPolicy Bypass -File "%WORKSPACE%\codex-remove.ps1" -Name "%PROJECT%"

 endlocal

