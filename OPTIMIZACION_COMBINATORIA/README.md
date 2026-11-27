# Optimización Combinatoria: programación de atención en colas bancarias

Proyecto en **Python** que decide en qué minuto inicia la atención de cada cliente y cuántas ventanillas deben estar activas en cada periodo.

## Objetivo
Minimizar la suma de ventanillas activas por periodo (*machine-periods*), atendiendo a cada cliente sin superar su espera máxima.

## Datos del problema
Cada instancia se lee desde SQL Server:

| Tabla | Columnas usadas |
| :--- | :--- |
| `Instance` | `instance_id`, `num_machines`, `period_length`, `num_periods` |
| `Job` | `instance_id`, `job_id`, `arrival_time`, `processing_time`, `max_wait` |

## Métodos

### Modelo DSM (exacto)
- Variable binaria `x(i,t)`: el trabajo `i` inicia en el minuto `t`.
- Variable entera `m(k)`: ventanillas activas en el periodo `k`.
- Restricciones: un único inicio por trabajo, capacidad minuto a minuto y máximo de ventanillas.
- Resolución con CBC mediante `PuLP`.

### Heurística *Feasibility Pump* (versión simplificada)
1. Se relaja `x(i,t)` a valores continuos entre 0 y 1; `m(k)` se mantiene entera.
2. Se redondea, eligiendo para cada trabajo el inicio de mayor valor.
3. Se calculan las ventanillas necesarias por periodo.

Se realiza una sola iteración, por lo que no se garantiza que la solución redondeada respete el máximo de ventanillas.

## Ejecución

```bash
pip install pulp pyodbc
python PROJECT_CODE.py
```

Requisitos: SQL Server (`localhost\SQLEXPRESS`), ODBC Driver 17, autenticación de Windows y la base `PROJECT_OPT_COMBI` con las tablas anteriores. El script muestra la instancia 1 y resuelve la instancia 2 (Ejemplo 2.5 del artículo de referencia) con ambos métodos.

## Integrantes
Rafaela López, Emanuel Salazar y Jacob Saltos.
