@echo off
title KeiBridge Project Structure Generator
color 0A

echo ==========================================
echo     KeiBridge Structure Generator
echo ==========================================
echo.

:: Root Folder
mkdir "KeiBridge"

cd "KeiBridge"

:: =========================
:: Folder Structure
:: =========================
mkdir "KeiBridge.UI"

mkdir "KeiBridge.Core"
mkdir "KeiBridge.Core\ADB"
mkdir "KeiBridge.Core\Device"
mkdir "KeiBridge.Core\Explorer"
mkdir "KeiBridge.Core\Transfer"
mkdir "KeiBridge.Core\Models"
mkdir "KeiBridge.Core\Services"
mkdir "KeiBridge.Core\Helpers"
mkdir "KeiBridge.Core\Logger"
mkdir "KeiBridge.Core\Exceptions"

mkdir "platform-tools"
mkdir "Data"
mkdir "Resources"
mkdir "Docs"

:: =========================
:: Empty Files
:: =========================
type nul > "KeiBridge.sln"
type nul > ".gitignore"
type nul > "LICENSE"
type nul > "README.md"

echo.
echo ==========================================
echo      Project berhasil dibuat!
echo ==========================================
echo.
echo Lokasi:
echo %cd%
echo.

pause