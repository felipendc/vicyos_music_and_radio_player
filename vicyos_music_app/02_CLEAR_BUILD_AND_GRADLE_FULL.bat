@echo off
title Flutter Clean Script
color 0A

echo ===============================
echo Cleaning Flutter + Gradle cache
echo ===============================

echo.
echo [1/5] Running flutter clean...
call flutter clean

echo.
echo [2/5] Removing android\build...
if exist android\build rd /s /q android\build

echo.
echo [3/5] Removing android\.gradle...
if exist android\.gradle rd /s /q android\.gradle

echo.
echo [4/5] Removing android\app\release
if exist android\app\release rd /s /q android\app\release

echo.
echo [5/5] Cleaning global Gradle cache...
if exist "%USERPROFILE%\.gradle\caches" rd /s /q "%USERPROFILE%\.gradle\caches"
if exist "%USERPROFILE%\.gradle\daemon" rd /s /q "%USERPROFILE%\.gradle\daemon"

@REM echo.
@REM echo Reinstalling dependencies...
@REM call flutter pub get

echo.
echo ===============================
echo Cleanup completed!
echo ===============================

echo.
echo Press any key to exit...
pause >nul
