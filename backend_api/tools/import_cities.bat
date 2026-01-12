@echo off
setlocal enabledelayedexpansion

REM Import Indonesian cities CSV into JSON using XAMPP PHP
set PHP_EXE=C:\xampp\php\php.exe
set SCRIPT=%~dp0import_cities.php

if not exist "%PHP_EXE%" (
  echo [ERROR] PHP CLI not found at %PHP_EXE%
  echo Please install XAMPP or adjust PHP_EXE path in this script.
  exit /b 1
)

set CSV=%1
if "%CSV%"=="" set CSV=%~dp0..\database\indonesia_cities_with_coords.csv

"%PHP_EXE%" "%SCRIPT%" "%CSV%"
if %errorlevel% neq 0 (
  echo [ERROR] Import failed.
  exit /b 1
)

echo [OK] Import completed.
exit /b 0
