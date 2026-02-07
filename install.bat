@echo off
title FairShare - Instalacion y Configuracion (Windows)

echo --- Verificando requisitos para FairShare ---

:: 1. Verificar Flutter
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo Error: Flutter no esta instalado o no esta en el PATH.
    echo Por favor, sigue las instrucciones en https://docs.flutter.dev/get-started/install/windows
    pause
    exit /b 1
)

echo Flutter detectado.

:: 2. Obtener dependencias
echo --- Descargando dependencias de Flutter ---
call flutter pub get

:: 3. Generar codigo (JSON serialization)
echo --- Generando modelos de datos ---
call flutter pub run build_runner build --delete-conflicting-outputs

echo --- Ejecutando tests unitarios ---
call flutter test test/logic_test.dart test/models_test.dart

echo --- Instalacion y configuracion completada con exito ---
echo Puedes ejecutar la aplicacion con 'flutter run' o compilarla con 'build.bat'
pause
