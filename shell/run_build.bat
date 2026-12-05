@echo off
setlocal EnableExtensions

rem ============================================================================
rem  MuseScore Studio local build helper (portable toolchain on D:)
rem
rem  Usage (from repository root):
rem    shell\run_build.bat            Build if needed, then launch (same as "run")
rem    shell\run_build.bat build      Incremental build
rem    shell\run_build.bat install    Build, then install into builds\MSVC\install
rem    shell\run_build.bat run        Build + install if needed, then launch
rem    shell\run_build.bat all        Build + install + launch
rem    shell\run_build.bat configure  Re-run CMake configure
rem    shell\run_build.bat help       Show this help
rem
rem  Optional: set BUILD_JOBS to override parallelism (default 4).
rem ============================================================================

rem Resolve repository root (parent of the shell directory)
set "SHELL_DIR=%~dp0"
if "%SHELL_DIR:~-1%"=="\" set "SHELL_DIR=%SHELL_DIR:~0,-1%"
for %%I in ("%SHELL_DIR%\..") do set "ROOT=%%~fI"

set "TOOLS=D:\apieWork\build-tools"
set "MSVC_DIR=%TOOLS%\vsenv\VC\Tools\MSVC\14.44.35207"
set "SDK_DIR=%TOOLS%\winsdk"
set "SDK_INC=%SDK_DIR%\microsoft.windows.sdk.cpp\c\Include\10.0.28000.0"
set "SDK_LIB=%SDK_DIR%\microsoft.windows.sdk.cpp.x64\c"
set "SDK_BIN=%SDK_DIR%\microsoft.windows.sdk.buildtools\bin\10.0.28000.0\x64"
set "QT_DIR=%TOOLS%\Qt-msvc\6.10.3\msvc2022_64"
set "CMAKE_DIR=%TOOLS%\cmake-3.31.6-windows-x86_64\bin"
set "NINJA_DIR=%TOOLS%\ninja"

set "BUILD_DIR=%ROOT%\builds\MSVC"
set "INSTALL_DIR=%BUILD_DIR%\install"
set "EXE=%INSTALL_DIR%\bin\MuseScoreStudio5.exe"

set "PATH=%MSVC_DIR%\bin\Hostx86\x64;%QT_DIR%\bin;%SDK_BIN%;%NINJA_DIR%;%CMAKE_DIR%;%PATH%"
set "INCLUDE=%MSVC_DIR%\include;%SDK_INC%\ucrt;%SDK_INC%\um;%SDK_INC%\shared;%SDK_INC%\winrt;%SDK_INC%\cppwinrt"
set "LIB=%MSVC_DIR%\lib\x64;%SDK_LIB%\ucrt\x64;%SDK_LIB%\um\x64"
set "QTDIR=%QT_DIR%"
if "%BUILD_JOBS%"=="" set "BUILD_JOBS=4"

set "ACTION=%~1"
if "%ACTION%"=="" set "ACTION=run"

if /I "%ACTION%"=="help"      goto :help
if /I "%ACTION%"=="-h"        goto :help
if /I "%ACTION%"=="--help"    goto :help
if /I "%ACTION%"=="build"     goto :build
if /I "%ACTION%"=="configure" goto :configure
if /I "%ACTION%"=="install"   goto :install
if /I "%ACTION%"=="run"       goto :run
if /I "%ACTION%"=="all"       goto :all

echo [run_build] Unknown action: %ACTION%
echo.
goto :help

:configure
echo [run_build] Configuring CMAKE_BUILD_TYPE=RelWithDebInfo ...
"%CMAKE_DIR%\cmake.exe" -S "%ROOT%" -B "%BUILD_DIR%" -G Ninja ^
    -DCMAKE_BUILD_TYPE=RelWithDebInfo ^
    -DCMAKE_C_COMPILER=cl -DCMAKE_CXX_COMPILER=cl ^
    -DCMAKE_PREFIX_PATH="%QT_DIR%\lib\cmake" ^
    -DCMAKE_INSTALL_PREFIX="%INSTALL_DIR%" ^
    -DMUSESCORE_BUILD_CONFIGURATION=app ^
    -DMUSE_APP_BUILD_MODE=dev ^
    -DMUSE_ENABLE_UNIT_TESTS=OFF
exit /b %ERRORLEVEL%

:build
echo [run_build] Building (jobs=%BUILD_JOBS%) ...
"%CMAKE_DIR%\cmake.exe" --build "%BUILD_DIR%" -j %BUILD_JOBS%
if errorlevel 1 exit /b 1
exit /b 0

:install
call :build
if errorlevel 1 exit /b 1
echo [run_build] Installing to "%INSTALL_DIR%" ...
"%CMAKE_DIR%\cmake.exe" --install "%BUILD_DIR%"
exit /b %ERRORLEVEL%

:run
if not exist "%EXE%" call :install
if errorlevel 1 goto :failed
if not exist "%EXE%" (
    echo [run_build] ERROR: executable not found: "%EXE%"
    goto :failed
)
echo [run_build] Starting "%EXE%" ...
start "" /D "%INSTALL_DIR%\bin" "%EXE%"
exit /b 0

:all
call :build
if errorlevel 1 goto :failed
call :install
if errorlevel 1 goto :failed
echo [run_build] Starting "%EXE%" ...
start "" /D "%INSTALL_DIR%\bin" "%EXE%"
exit /b 0

:failed
echo.
echo [run_build] Failed. Press any key to close this window...
pause >nul
exit /b 1

:help
echo MuseScore Studio local build helper
echo.
echo   shell\run_build.bat            Build if needed, then launch (same as "run")
echo   shell\run_build.bat build      Incremental build
echo   shell\run_build.bat install    Build, then install into builds\MSVC\install
echo   shell\run_build.bat run        Build + install if needed, then launch
echo   shell\run_build.bat all        Build + install + launch
echo   shell\run_build.bat configure  Re-run CMake configure
echo   shell\run_build.bat help       Show this help
echo.
echo   Build dir : %BUILD_DIR%
echo   Install   : %INSTALL_DIR%
echo   Executable: %EXE%
exit /b 0
