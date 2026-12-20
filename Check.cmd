@echo off
setlocal
cd /d "%~dp0"
set "PATH=%USERPROFILE%\.elan\bin;%PATH%"
lean --version || exit /b 1
lean -DwarningAsError=true ThreeWay.lean
set "result=%errorlevel%"
echo Exit code: %result%
if "%~1"=="" pause
exit /b %result%
