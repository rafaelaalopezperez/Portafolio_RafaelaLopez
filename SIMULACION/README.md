# Simulación de compra diaria de pitahayas

Aplicación de escritorio en **C# (Windows Forms)** que usa **simulación Monte Carlo** para estimar la ganancia de comprar una cantidad fija de pitahayas cada día cuando la demanda es incierta. Corresponde al modelo de inventario de un periodo, conocido como *problema del vendedor de periódicos*.

## Planteamiento

Cada día se compra la misma cantidad de pitahayas. La demanda depende del tipo de día y las unidades no vendidas se devuelven por un valor menor al costo.

| Parámetro | Valor por unidad |
| :--- | ---: |
| Costo de compra | $0,33 |
| Precio de venta | $0,50 |
| Devolución (no vendido) | $0,05 |
| Penalización por demanda insatisfecha | $0,17 |

### Probabilidad del tipo de día

| Tipo de día | Probabilidad |
| :--- | ---: |
| Bueno | 0,35 |
| Regular | 0,45 |
| Malo | 0,20 |

### Probabilidad de la demanda según el tipo de día

| Demanda | Bueno | Regular | Malo |
| ---: | ---: | ---: | ---: |
| 40 | 0,03 | 0,10 | 0,44 |
| 50 | 0,05 | 0,18 | 0,22 |
| 60 | 0,15 | 0,40 | 0,16 |
| 70 | 0,20 | 0,20 | 0,12 |
| 80 | 0,35 | 0,08 | 0,06 |
| 90 | 0,15 | 0,04 | 0,00 |
| 100 | 0,07 | 0,00 | 0,00 |

## Funcionamiento

Para cada uno de los **20 días** simulados:

1. Se genera un número aleatorio entre 1 y 100 para determinar el tipo de día.
2. Se genera un segundo número aleatorio para determinar la demanda.
3. Se calcula la ganancia del día:

```text
Ganancia = Ingreso - Costo + Devolución - Penalización

Ingreso      = min(demanda, compra) × 0,50
Costo        = compra × 0,33
Devolución   = max(0, compra - demanda) × 0,05
Penalización = max(0, demanda - compra) × 0,17
```

## Funcionalidades

- Ingreso de la cantidad diaria a comprar (70 por defecto), con validación de la entrada.
- Tabla con el detalle diario: números aleatorios, tipo de día, demanda, ingreso, pérdida, costo, devolución y ganancia.
- Ganancia total de los 20 días.
- Gráfico de ganancias diarias que destaca el mejor día (verde) y el peor (rojo).

## Archivos principales

| Archivo | Contenido |
| :--- | :--- |
| `Program.cs` | Punto de entrada de la aplicación |
| `Proyecto_Pitahayas.cs` | Lógica de la simulación |
| `Proyecto_Pitahayas.Designer.cs` | Diseño de la interfaz |
| `Proyecto_Pitahayas.resx` | Recursos del formulario |

## Ejecución

**Requisitos:** Windows y Visual Studio con la carga de trabajo de desarrollo de escritorio de .NET (el gráfico usa `System.Windows.Forms.DataVisualization`, de .NET Framework).

1. Abrir el archivo de solución (`.sln`) o de proyecto (`.csproj`) en Visual Studio.
2. Compilar y ejecutar con `F5`.
3. Ingresar la cantidad a comprar y presionar **Simular Nueva Ejecución**.

Los resultados cambian en cada ejecución porque la demanda se genera aleatoriamente. Para comparar cantidades de compra conviene repetir la simulación varias veces con cada una.
