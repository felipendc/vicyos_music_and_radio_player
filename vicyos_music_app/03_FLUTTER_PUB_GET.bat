@echo off
title Flutter pub get cript
color 0A

echo ===============================
echo  Flutter Pub Get Script
echo ===============================

echo.
echo Installing dependencies...
call flutter pub get

echo.
echo Press any key to exit...
pause >nul
