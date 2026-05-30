@echo off
chcp 65001 >nul

:: Включение поддержки ANSI-кодов в текущей сессии CMD
for /f %%a in ('echo prompt $E^|cmd') do set "ESC=%%a"

set DIR="%~dp0"

echo %ESC%[41;97mupdate openvino sources%ESC%[0m
cd ./openvino && git pull && git submodule init && git submodule update --recursive
cd ./src/plugins/intel_gpu/thirdparty/onednn_gpu && git checkout main && git pull
@REM cd ../
cd %DIR%
echo %ESC%[41;97mupdate openvino.genai sources%ESC%[0m
cd ./openvino.genai && git pull && git submodule init && git submodule update --recursive
cd ../

echo %ESC%[41;97mbuild openvino%ESC%[0m
cd %DIR%
@REM cd ./openvino
@REM mkdir build 
@REM cd build
pwd

set "INSTALL_DIR_NAME=install"
set "INSTALL_DIR=%DIR%\%INSTALL_DIR_NAME%"

call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"

@REM cmake -G Ninja -Wno-dev -DCMAKE_BUILD_TYPE=Release ..
cmake -G Ninja -Wno-dev -DCMAKE_BUILD_TYPE=Release -S ./openvino -B ./openvino/build
cmake --build ./openvino/build --parallel
if %ERRORLEVEL% neq 0 goto :END

echo %ESC%[41;97minstall openvino%ESC%[0m
cmake --install ./openvino/build --prefix ./%INSTALL_DIR_NAME%
if %ERRORLEVEL% neq 0 goto :END

echo %ESC%[41;97mbuild openvino.genai%ESC%[0m
pwd

@REM cd %DIR%
@REM cd ./openvino.genai

call "%INSTALL_DIR%\setupvars.bat"
set OpenVINO_DIR=%INSTALL_DIR%\runtime
set PYTHONPATH=%INSTALL_DIR%\python;%CD%\build;%PYTHONPATH%
set OPENVINO_LIB_PATHS=%INSTALL_DIR%\bin\intel64\Release;%OPENVINO_LIB_PATHS%
set PATH=%OPENVINO_LIB_PATHS%;%PATH%

@REM cmake -G Ninja -Wno-dev -DCMAKE_BUILD_TYPE=Release -S ./openvino.genai -B ./openvino.genai/build/
cmake -DCMAKE_BUILD_TYPE=Release -S ./openvino.genai -B ./openvino.genai/build/
cmake --build ./openvino.genai/build/ --config Release -j8

if %ERRORLEVEL% neq 0 goto :END

echo %ESC%[41;97minstall openvino.genai%ESC%[0m
cmake --install ./openvino.genai/build/ --config Release --prefix ./%INSTALL_DIR_NAME%
if %ERRORLEVEL% neq 0 goto :END

:END
cd %DIR%
if %ERRORLEVEL% neq 0 exit /b %ERRORLEVEL%