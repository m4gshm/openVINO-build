setlocal enabledelayedexpansion

set CONFIG=Release
set "ROOT=%~dp0"

echo ============================================
echo Running build-openvino.genai.bat
echo ============================================

set INSTALL_DIR=%ROOT%dist
set OpenVINO_DIR=%INSTALL_DIR%\runtime\cmake
set PYTHONPATH=%INSTALL_DIR%\python;%ROOT%build;%PYTHONPATH%
set PATH=%INSTALL_DIR%\runtime\bin\intel64\Release;%PATH%

cd /d "%ROOT%openvino.genai" || exit /b 1
git pull --recurse-submodules || exit /b 1
git submodule update --init --recursive || exit /b 1

cmake -DCMAKE_BUILD_TYPE=%CONFIG% -DOpenVINO_DIR=!OpenVINO_DIR! -S ./ -B ./build/ || exit /b 1

cmake --build ./build/ --config %CONFIG% -j || exit /b 1

cmake --install ./build/ --config %CONFIG% --prefix "%INSTALL_DIR%" || exit /b 1

cd /d "%ROOT%"
exit /b 0

