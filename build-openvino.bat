@echo off
setlocal

set CONFIG=Release
set "ROOT=%~dp0"

echo ============================================
echo Running build-openvino.bat
echo ============================================

cd /d "%ROOT%openvino" || exit /b 1
git pull --recurse-submodules || exit /b 1
git submodule update --init --recursive || exit /b 1

if not exist build mkdir build
cd build || exit /b 1

cmake -G "Visual Studio 18 2026" .. || exit /b 1
cmake --build . --config %CONFIG% -j || exit /b 1
cmake --install . --config %CONFIG% --prefix "%ROOT%dist" || exit /b 1

cd /d "%ROOT%"
exit /b 0
