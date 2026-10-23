@echo off
setlocal

set "ROOT=%~dp0"

echo ============================================
echo Running build.bat
echo ============================================

call build-openvino.bat
if errorlevel 1 goto :FAIL

call build-openvino.genai.bat
if errorlevel 1 goto :FAIL

cd /d "%ROOT%"
echo BUILD SUCCEEDED
exit /b 0

:FAIL
cd /d "%ROOT%"
echo BUILD FAILED
exit /b 1
