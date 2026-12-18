@echo off
title Flutter Clean Script
color 0A

echo ===============================
echo Cleaning Flutter + Gradle cache
echo ===============================

echo.
echo [1/6] Running flutter clean...
call flutter clean

echo.
echo [2/6] Removing android\build...
if exist android\build rd /s /q android\build

echo.
echo [3/6] Removing android\.gradle...
if exist android\.gradle rd /s /q android\.gradle

echo.
echo [4/6] Removing android\app\release
if exist android\app\release rd /s /q android\app\release

echo.
echo [5/6] Cleaning global Gradle cache...
if exist "%USERPROFILE%\.gradle\caches" rd /s /q "%USERPROFILE%\.gradle\caches"
if exist "%USERPROFILE%\.gradle\daemon" rd /s /q "%USERPROFILE%\.gradle\daemon"

echo.
echo ===============================
echo Cleanup completed!
echo ===============================


echo.
echo [6/6] Reinstalling dependencies...
call flutter pub get

echo.

echo.
echo Building with Gradle...

cd android

call gradlew clean
call gradlew assembleRelease

cd ..

echo.
echo Build finished!

echo.
echo Press any key to exit...
pause >nul
