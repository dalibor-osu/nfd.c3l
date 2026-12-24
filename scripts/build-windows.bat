@echo off
setlocal
set ARCH=%1
if "%ARCH%"=="" set ARCH=x64
if "%ARCH%"=="x64" (set TARGET=windows-x64) else (set TARGET=windows-aarch64)

for /f "usebackq delims=" %%i in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set VS=%%i
set "PATH=%PATH%;%VS%\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin"

cd /d "%~dp0.."
cmake -S nativefiledialog-extended -B build\%TARGET% -A %ARCH% -DNFD_BUILD_TESTS=OFF -DNFD_INSTALL=OFF || exit /b 1
cmake --build build\%TARGET% --config Release || exit /b 1
if not exist libs\%TARGET% mkdir libs\%TARGET%
copy /y build\%TARGET%\src\Release\nfd.lib libs\%TARGET%\nfd.lib || exit /b 1
