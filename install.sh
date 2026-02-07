#!/bin/bash

# FairShare - Script de Instalación y Configuración (Linux)

echo "--- Verificando requisitos para FairShare ---"

# 1. Verificar Flutter
if ! command -v flutter &> /dev/null
then
    echo "Error: Flutter no está instalado o no está en el PATH."
    echo "Por favor, sigue las instrucciones en https://docs.flutter.dev/get-started/install/linux"
    exit 1
fi

echo "Flutter detectado: $(flutter --version | head -n 1)"

# 2. Obtener dependencias
echo "--- Descargando dependencias de Flutter ---"
flutter pub get

# 3. Generar código (JSON serialization)
echo "--- Generando modelos de datos ---"
flutter pub run build_runner build --delete-conflicting-outputs

echo "--- Ejecutando tests unitarios ---"
flutter test test/logic_test.dart test/models_test.dart

echo "--- Instalación y configuración completada con éxito ---"
echo "Puedes ejecutar la aplicación con 'flutter run' o compilarla con './build.sh'"
