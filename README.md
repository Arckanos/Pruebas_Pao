# FairShare - Gastos entre Amigos

Aplicación móvil desarrollada en Flutter para la división equitativa de gastos en grupos de amigos.

## Características

- **Gestión de Grupos:** Crea múltiples grupos con integrantes personalizados.
- **Registro de Compras:**
  - Desglose por ítems.
  - Soporte para múltiples pagadores (con montos específicos).
  - Selección explícita de consumidores por compra.
  - **Lógica de Redondeo:** El sistema maneja únicamente números enteros. El sobrante de la división se asigna automáticamente a los consumidores que también fueron pagadores (priorizando el mayor aporte), garantizando que el balance total siempre sea cero.
- **Balances y Pagos:**
  - Cálculo automático de balances netos por persona.
  - Algoritmo de optimización de deudas para minimizar el número de transferencias.
  - Registro independiente de pagos/liquidaciones.
- **Persistencia Local:** Los datos se guardan en archivos JSON en el almacenamiento local del dispositivo (un archivo por grupo).
- **Exportación:** Generación de archivos Excel (.xlsx) detallados con toda la información del grupo (personas, compras, ítems, pagos y balances).

## Arquitectura

El proyecto sigue una separación clara de responsabilidades:

- `lib/domain/models`: Entidades de dominio con serialización JSON.
- `lib/logic`: Lógica de negocio pura (cálculo de balances, redondeo, optimización de deudas, exportación Excel).
- `lib/data`: Capa de persistencia (repositorio de archivos).
- `lib/ui`: Interfaz de usuario organizada por pantallas y widgets.

## Requisitos y ejecución

- Flutter SDK (canal stable).
- Los tests unitarios de la lógica se encuentran en la carpeta `test/`.

### Automatización (Scripts)

Se han incluido scripts para facilitar la instalación y compilación:

#### En Linux:
1.  Otorgar permisos: `chmod +x install.sh build.sh`
2.  Instalar y configurar: `./install.sh`
3.  Compilar APK: `./build.sh`

#### En Windows:
1.  Instalar y configurar: `install.bat`
2.  Compilar APK: `build.bat`

Los scripts de instalación verifican la presencia de Flutter, descargan dependencias, generan los modelos de datos y ejecutan los tests unitarios.
