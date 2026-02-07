# Documentación Técnica - FairShare

## Diseño del Modelo de Datos

El sistema se basa en las siguientes entidades:

1.  **Person**: Identificada por un UUID y un nombre.
2.  **Item**: Un componente de una compra con descripción y precio entero.
3.  **Payer**: Representa el aporte de una persona a una compra específica.
4.  **Purchase**: Contiene una lista de ítems, una lista de pagadores y una lista de IDs de consumidores.
5.  **Payment**: Registro de una transferencia directa entre dos personas para saldar deudas.
6.  **Group**: Agrupa miembros, compras y pagos.

## Algoritmo de Balances y Pagos

### Cálculo de Balances
El balance de cada persona se calcula como:
`Balance = Total Pagado - Total Consumido`

- **Total Pagado**: Suma de todos sus aportes en compras + pagos realizados a otros - pagos recibidos.
- **Total Consumido**: Suma de su participación en cada compra.

### Regla de Redondeo
Para evitar decimales:
1.  Se calcula la base: `total_compra // cant_consumidores`.
2.  El resto (`total_compra % cant_consumidores`) se distribuye de a $1 entre los consumidores que también pagaron en esa compra, empezando por el que más pagó.
3.  Si ningún consumidor pagó, se distribuye entre los consumidores por orden alfabético/ID.

### Optimización de Deudas
Se utiliza un algoritmo *greedy*:
1.  Se obtienen dos listas: Deudores y Acreedores.
2.  El deudor con mayor deuda paga al acreedor con mayor saldo a favor.
3.  Se actualizan los balances y se repite hasta que todos los saldos sean cero.

## Persistencia
Se utiliza el sistema de archivos local. Cada grupo se serializa a un objeto JSON y se guarda en un archivo con nombre `<uuid>.json` dentro del directorio de documentos de la aplicación.

## Exportación a Excel
Utiliza la librería `excel` para generar un libro con 7 hojas:
- **Personas**: Lista de integrantes.
- **Compras**: Resumen de cada compra.
- **Ítems**: Detalle de cada ítem de cada compra.
- **Pagadores**: Quién puso dinero en cada compra.
- **Consumidores**: Quién participó de cada compra.
- **Pagos**: Historial de liquidaciones entre personas.
- **Balances**: El estado final de las cuentas.
