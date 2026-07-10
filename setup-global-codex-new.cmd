 @echo off
 setlocal

 set BIN_DIR=C:\Users\Administrator\bin
 set CMD_FILE=%BIN_DIR%\codex-new.cmd

 if not exist "%BIN_DIR%" mkdir "%BIN_DIR%"

 copy "C:\Users\Administrator\Workspace\codex-new.cmd" "%CMD_FILE%" >nul
 if errorlevel 1 (
     echo Failed to copy codex-new.cmd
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
 echo Global commands installed: codex-new and codex-remove ^<type^> ^<name^>
 echo Example: codex-new web blog
 echo.
 echo Restart your terminal to use the new command.

 endlocal

