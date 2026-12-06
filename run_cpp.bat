@echo off
setlocal

cd /d "%~dp0"

rem Relative tool directories are resolved from the checkout.
if not defined QT_DIR set "QT_DIR=.\tools\qt"
if not defined MINGW_DIR set "MINGW_DIR=.\tools\mingw"
for %%D in ("%QT_DIR%") do set "QT_DIR=%%~fD"
for %%D in ("%MINGW_DIR%") do set "MINGW_DIR=%%~fD"
if not defined CMAKE_EXE for /f "delims=" %%I in ('where cmake.exe 2^>nul') do if not defined CMAKE_EXE set "CMAKE_EXE=%%I"
if not defined NINJA_EXE for /f "delims=" %%I in ('where ninja.exe 2^>nul') do if not defined NINJA_EXE set "NINJA_EXE=%%I"

set "QTFRAMEWORK_BYPASS_LICENSE_CHECK=1"
set "PATH=%MINGW_DIR%\bin;%QT_DIR%\bin;%PATH%"

if not exist "%CMAKE_EXE%" (
    echo Khong tim thay CMake. Them cmake vao PATH hoac dat CMAKE_EXE.
    pause
    exit /b 1
)

if not exist "%NINJA_EXE%" (
    echo Khong tim thay Ninja. Them ninja vao PATH hoac dat NINJA_EXE.
    pause
    exit /b 1
)

if not exist "%QT_DIR%\bin\Qt6Core.dll" (
    echo Khong tim thay Qt tai: %QT_DIR%
    pause
    exit /b 1
)

echo Dang configure C++ project...
"%CMAKE_EXE%" -S . -B build -G Ninja ^
    -DCMAKE_PREFIX_PATH="%QT_DIR%" ^
    -DCMAKE_MAKE_PROGRAM="%NINJA_EXE%" ^
    -DCMAKE_C_COMPILER="%MINGW_DIR%\bin\gcc.exe" ^
    -DCMAKE_CXX_COMPILER="%MINGW_DIR%\bin\g++.exe"

if errorlevel 1 (
    echo Configure that bai.
    pause
    exit /b 1
)

echo Dang build main.cpp...
"%CMAKE_EXE%" --build build

if errorlevel 1 (
    echo Build that bai.
    pause
    exit /b 1
)

echo Dang chay test parser MAVLink/MSP...
build\test_protocol.exe
if errorlevel 1 (
    echo Test that bai.
    pause
    exit /b 1
)

echo Dang chay DroneAutomationCpp...
build\DroneAutomationCpp.exe

endlocal
