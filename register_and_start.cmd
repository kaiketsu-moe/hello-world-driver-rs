@echo off
set DRIVER_NAME=hello_driver
set BIN_PATH=%~dp0target\debug\hello_driver.sys
set WDF_VER=1.33

echo [1/4] Stopping and deleting old service...
sc stop %DRIVER_NAME%
sc delete %DRIVER_NAME%
timeout /t 1 /nobreak >nul

echo [2/4] Creating service...
sc create %DRIVER_NAME% binPath= "%BIN_PATH%" type= kernel start= demand
if %ERRORLEVEL% NEQ 0 exit /b %ERRORLEVEL%

echo [3/4] Configuring WDF Registry (Critical for KMDF)...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Wdf\Kmdf\Driver\%DRIVER_NAME%" /v KmdfLibraryVersion /t REG_SZ /d "%WDF_VER%" /f
if %ERRORLEVEL% NEQ 0 (
    echo FAILED to update registry! Run as Admin.
    exit /b
)

REM Set dependency just in case, though registry settings usually suffice for loader
sc config %DRIVER_NAME% depend= Wdf01000

echo [4/4] Starting service...
sc start %DRIVER_NAME%

echo.
echo Check DebugView/DbgView for "Hello World!" output.
