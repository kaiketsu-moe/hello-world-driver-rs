@echo off
REM ============================================
REM WDK Environment Setup Script for windows-drivers-rs
REM ============================================

REM WDK paths configuration
set "WDK_ROOT=C:\Program Files (x86)\Windows Kits\10"
set "WDK_VERSION=10.0.22621.0"
set "VS_PATH=C:\Program Files\Microsoft Visual Studio\2022\Community"

REM Set WDK environment variables required by wdk-build
set "WDKContentRoot=%WDK_ROOT%\"
set "WDKBinRoot=%WDK_ROOT%\bin\%WDK_VERSION%"
set "WDKToolRoot=%WDK_ROOT%\Tools\%WDK_VERSION%"
set "Version_Number=%WDK_VERSION%"
set "WindowsSdkBinPath=%WDK_ROOT%\bin"

REM Add WDK bin and tools to PATH
set "PATH=%WDKBinRoot%\x64;%WDKBinRoot%\x86;%WindowsSdkBinPath%\x64;%WDKToolRoot%\x64;%PATH%"

REM Set INCLUDE for WDK headers
set "INCLUDE=%WDK_ROOT%\Include\%WDK_VERSION%\km;%WDK_ROOT%\Include\%WDK_VERSION%\shared;%WDK_ROOT%\Include\%WDK_VERSION%\um;%WDK_ROOT%\Include\wdf\kmdf\1.33;%INCLUDE%"

REM Set LIB for WDK libraries
set "LIB=%WDK_ROOT%\Lib\%WDK_VERSION%\km\x64;%WDK_ROOT%\Lib\wdf\kmdf\x64\1.33;%LIB%"

set "BINDGEN_EXTRA_CLANG_ARGS=--target=x86_64-pc-windows-msvc -fms-extensions -fms-compatibility -D_AMD64_ -D_M_AMD64"

REM Print environment
echo WDKContentRoot=%WDKContentRoot%
echo WDKBinRoot=%WDKBinRoot%
echo WDK Environment configured successfully!

REM Run cargo build passed as argument or default to build
REM Run cargo build passed as argument or default to build
IF NOT "%1"=="" GOTO :RunCustomCommand

:RunDefaultBuild
cargo build
GOTO :CheckBuild

:RunCustomCommand
%*
REM If custom command failed, we might still want to try signing if it was a build command, 
REM but simpler to just fall through or exit. Assuming if user passes args, they handle it.
REM But for "cargo make", we might want to sign after? 
REM Let's check errorlevel.
IF %ERRORLEVEL% NEQ 0 (
    echo Command failed with error %ERRORLEVEL%
    REM Optional: decide if we exit or try signing.
)

:CheckBuild
REM Check if driver exists and sign it
IF NOT EXIST target\debug\hello_driver.sys GOTO :DriverNotFound

echo check driver signature...
set "SIGNTOOL=C:\Program Files (x86)\Windows Kits\10\bin\10.0.22621.0\x64\signtool.exe"
"%SIGNTOOL%" sign /v /fd sha256 /s My /n "RustDriverDev" /t http://timestamp.digicert.com target\debug\hello_driver.sys
IF %ERRORLEVEL% EQU 0 echo Driver signed successfully!
GOTO :EOF

:DriverNotFound
echo Driver file not found at target\debug\hello_driver.sys
GOTO :EOF

