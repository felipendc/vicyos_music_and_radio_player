@echo off
title Flutter Clean Script
color 0A

echo ===============================
echo Cleaning Flutter + Gradle cache
echo ===============================

echo.
echo [1/4] Running flutter clean...
call flutter clean

echo.
echo [2/4] Removing android\build...
if exist android\build rd /s /q android\build

echo.
echo [3/4] Removing android\.gradle...
if exist android\.gradle rd /s /q android\.gradle

echo.
echo [4/4] Removing android\app\release
if exist android\app\release rd /s /q android\app\release

@REM echo.
@REM echo Cleaning global Gradle cache...
@REM if exist "%USERPROFILE%\.gradle\caches" rd /s /q "%USERPROFILE%\.gradle\caches"
@REM if exist "%USERPROFILE%\.gradle\daemon" rd /s /q "%USERPROFILE%\.gradle\daemon"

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
