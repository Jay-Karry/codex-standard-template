 @echo off
 setlocal

 powershell -ExecutionPolicy Bypass -File "%~dp0install-template.ps1" %*

 endlocal
