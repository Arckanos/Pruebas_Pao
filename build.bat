@echo off
title FairShare - Compilacion (Windows)

echo --- Iniciando compilacion de FairShare ---

:: 1. Obtener dependencias
call flutter pub get

:: 2. Compilar APK (Android)
echo --- Compilando APK (Release) ---
call flutter build apk --release

if %errorlevel% equ 0 (
    echo --- Compilacion exitosa ---
    echo El archivo APK se encuentra en: build\app\outputs\flutter-apk\app-release.apk
) else (
    echo --- Error en la compilacion ---
    pause
    exit /b 1
)
pause
