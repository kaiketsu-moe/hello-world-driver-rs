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
set "WDKToolRoot=%WDK_ROOT%\Tools"
set "Version_Number=%WDK_VERSION%"
set "WindowsSdkBinPath=%WDK_ROOT%\bin"

REM Add WDK bin to PATH
set "PATH=%WDKBinRoot%\x64;%PATH%"

REM Set INCLUDE for WDK headers
set "INCLUDE=%WDK_ROOT%\Include\%WDK_VERSION%\km;%WDK_ROOT%\Include\%WDK_VERSION%\shared;%WDK_ROOT%\Include\%WDK_VERSION%\um;%WDK_ROOT%\Include\wdf\kmdf\1.33;%INCLUDE%"

REM Set LIB for WDK libraries
set "LIB=%WDK_ROOT%\Lib\%WDK_VERSION%\km\x64;%WDK_ROOT%\Lib\wdf\kmdf\x64\1.33;%LIB%"

set "BINDGEN_EXTRA_CLANG_ARGS=--target=x86_64-pc-windows-msvc -fms-extensions -fms-compatibility -D_AMD64_ -D_M_AMD64"

REM Print environment
echo WDKContentRoot=%WDKContentRoot%
echo WDKBinRoot=%WDKBinRoot%
echo WDK Environment configured successfully!

REM Run the command passed as arguments
%*
