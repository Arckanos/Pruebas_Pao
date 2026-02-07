#!/bin/bash

# FairShare - Script de Compilación (Linux)

echo "--- Iniciando compilación de FairShare ---"

# 1. Limpiar (opcional pero recomendado)
# flutter clean

# 2. Obtener dependencias por si acaso
flutter pub get

# 3. Compilar APK (Android)
echo "--- Compilando APK (Release) ---"
flutter build apk --release

# Nota: Si se desea compilar para otras plataformas:
# flutter build linux
# flutter build web

if [ $? -eq 0 ]; then
    echo "--- Compilación exitosa ---"
    echo "El archivo APK se encuentra en: build/app/outputs/flutter-apk/app-release.apk"
else
    echo "--- Error en la compilación ---"
    exit 1
fi
