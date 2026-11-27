# Optimización Numérica: modelo predictivo en la industria cosmética

Proyecto en **Python** y **SQL Server** para ajustar modelos del precio de productos cosméticos mediante métodos de optimización numérica.

## Archivos

| Archivo | Contenido |
| :--- | :--- |
| [`SQLQuery2.sql`](SQLQuery2.sql) | Selección de variables y filtrado de nulos |
| [`FINAL_PROJECT_CODE.py`](FINAL_PROJECT_CODE.py) | Ajuste de modelos, comparación de métodos y exportación de resultados |

## Datos
La consulta crea la tabla `supply_chain_model` a partir de `supply_chain_data`.

- **Respuesta:** precio (`Price`).
- **Covariables:** costos de manufactura, costos de envío, volumen de producción y tiempo de manufactura.

## Metodología

### Regresión lineal
Variables estandarizadas y función de pérdida de mínimos cuadrados, `f(β) = (1/2n)‖Xβ − y‖²`.

| Método | Descripción |
| :--- | :--- |
| Newton | Derivadas con `autograd` y tamaño de paso por búsqueda de sección dorada |
| *Trust Region* (simplificado) | Newton regularizado con parámetro fijo y búsqueda de sección dorada |
| Descenso del gradiente | Tasa de aprendizaje fija de 0,1 |

El gradiente y el hessiano analíticos se comparan con los de `autograd`.

### Modelo no lineal (potencia)
`y = θ0 · x1^θ1 · x2^θ2 · x3^θ3 · x4^θ4`, ajustado con Newton y *Trust Region*. Usa las covariables en su escala original y la respuesta estandarizada.

## Ejecución

1. Cargar los datos en la tabla `supply_chain_data` de la base `PROJECT_OPT_NUM`.
2. Ejecutar la consulta SQL.
3. Crear la tabla de resultados:

```sql
CREATE TABLE resultados_modelo (
    metodo VARCHAR(50),
    beta0 FLOAT, beta1 FLOAT, beta2 FLOAT, beta3 FLOAT, beta4 FLOAT,
    f_beta FLOAT,
    iteraciones INT
);
```

4. Instalar dependencias y ejecutar:

```bash
pip install numpy pandas autograd pyodbc
python FINAL_PROJECT_CODE.py
```

Requisitos: SQL Server (`localhost\SQLEXPRESS`), ODBC Driver 17 y autenticación de Windows.

## Integrantes
Rafaela López, Emanuel Salazar, Jacob Saltos y Samantha Sancan.
