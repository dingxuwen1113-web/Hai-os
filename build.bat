@echo off
REM Hai OS 构建脚本
REM 使用 CLion bundled MinGW

setlocal

REM 设置 CLion MinGW 路径
set CLION_MINGW=C:\Program Files\JetBrains\CLion 2025.3.3\bin\mingw\bin
set CLION_CMAKE=C:\Program Files\JetBrains\CLion 2025.3.3\bin\cmake\win\x64\bin\cmake.exe
set CLION_NINJA=C:\Program Files\JetBrains\CLion 2025.3.3\bin\ninja\win\x64\ninja.exe

REM 添加 MinGW 到 PATH
set PATH=%CLION_MINGW%;%PATH%

REM 切换到项目目录
cd /d "%~dp0"

echo ========================================
echo Hai OS Build Script
echo ========================================
echo.

REM 清理旧构建
if exist cmake-build-debug (
    echo Cleaning old build...
    rmdir /S /Q cmake-build-debug
)

REM 创建构建目录
mkdir cmake-build-debug

REM 配置 CMake
echo Configuring CMake...
"%CLION_CMAKE%" -B cmake-build-debug -S . -G Ninja -DCMAKE_BUILD_TYPE=Debug -DCMAKE_MAKE_PROGRAM="%CLION_NINJA%"

if errorlevel 1 (
    echo.
    echo CMake configuration failed!
    pause
    exit /b 1
)

echo.
echo Building...
"%CLION_CMAKE%" --build cmake-build-debug --target haios

if errorlevel 1 (
    echo.
    echo Build failed!
    pause
    exit /b 1
)

echo.
echo ========================================
echo Build successful!
echo ========================================
echo.
echo Executable: cmake-build-debug\haios.exe
echo.

pause
