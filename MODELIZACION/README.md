# Modelización del Transporte

Dos modelos de ruteo formulados como programas enteros mixtos en **GAMS**.

| Archivo | Problema |
| :--- | :--- |
| [`PVRP.gms`](PVRP.gms) | *Period Vehicle Routing Problem*: caso Ecuador |
| [`PROYECTO.gms`](PROYECTO.gms) | *Rural Postman Problem* con costos dependientes de la carga (RPP-LC) |

---

## 1. PVRP: caso Ecuador

### Objetivo
Asignar a cada cliente un patrón semanal de visitas y diseñar las rutas diarias que minimicen la distancia total recorrida.

### Datos del problema
- 1 depósito (Guayaquil, `GYE`) y 10 clientes: `ATF`, `BAB`, `CUE`, `MAC`, `MCH`, `MIL`, `QUE`, `STO`, `TUA`, `UIO`.
- Horizonte de 5 días (lunes a viernes).
- 3 vehículos con capacidad de 100 unidades.
- 7 patrones de visita, según una frecuencia de 1 a 3 visitas por semana.
- Matriz de distancias asimétrica y demanda por visita para cada cliente.

### Formulación
- **Variables:** `x(i,j,k,t)` (arco recorrido por vehículo y día), `y(i,r)` (patrón asignado) y `u(i,k,t)` (orden de visita).
- **Restricciones:** un patrón por cliente, visitas en los días del patrón, conservación de flujo, salida y regreso al depósito, capacidad y eliminación de subtoures (Miller-Tucker-Zemlin).
- **Parámetros de resolución:** brecha relativa de 2 % y límite de 300 segundos.

### Salida
Distancia total (`Z.l`), patrones asignados (`y.l`) y arcos activos (`rutas_activas`).

---

## 2. RPP-LC

### Objetivo
Encontrar el recorrido que atiende todas las aristas requeridas con el menor costo, cuando este depende de la carga que lleva el vehículo.

### Referencia
De Santis, Landete, Cabezas, Sanchis y Peiró (2025). *A modified single-objective genetic algorithm for solving the rural postman problem with load-dependent costs*. Knowledge-Based Systems, 312, 113146. Sección 2.2.

El archivo implementa el modelo matemático en GAMS, no el algoritmo genético del artículo.

### Instancia
Ejemplo ilustrativo del artículo (Fig. 1):
- 7 nodos y 11 aristas de longitud 1; el depósito es el nodo 1.
- Aristas requeridas: (2,4), (3,6) y (5,7), con demandas 10, 10 y 100.
- Carga inicial `Q = 120`.
- Tres escenarios de peso vacío del vehículo: `W = 0, 10, 100`.

### Formulación
Variables de servicio y de recorrido en vacío (*deadheading*), carga por periodo, linealización de los productos carga × binaria y conservación de flujo.

### Salida
Costo y estado del modelo por escenario (`reporte`), además de `servicio` y `deadhead`, que corresponden al último escenario resuelto.

---

## Ejecución

```bash
gams PVRP.gms
gams PROYECTO.gms
```

También se pueden abrir y ejecutar desde GAMS Studio. Según el tamaño del modelo, puede requerirse una licencia superior a la de demostración.
