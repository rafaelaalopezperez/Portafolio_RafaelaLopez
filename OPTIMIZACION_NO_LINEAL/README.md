# Optimización No Lineal y Estocástica: simulación de líneas de espera

Modelo de simulación de eventos discretos en **FlexSim** para evaluar la capacidad operativa de un sistema de atención, una farmacia, bajo condiciones estocásticas.

## Archivo
[`PROYECTO.fsm`](PROYECTO.fsm) (FlexSim 27.0)

## Objetivo
Analizar el comportamiento de la cola y de los servidores para identificar oportunidades de mejora en la capacidad de atención.

## Configuración del modelo

| Elemento | Objeto en FlexSim | Configuración |
| :--- | :--- | :--- |
| Llegadas | `Entrada` | Tiempo entre llegadas exponencial, media de 3 min |
| Fila | `Cola` | Capacidad máxima de 5 |
| Servidores | `Processor1`, `Processor2` | Tiempo de servicio exponencial, media de 7 min cada uno |
| Personal | `Operator` | Operarios de apoyo |
| Salidas | `Clientes atendidos`, `Clientes no atendidos` | Conteo de clientes por resultado |

## Indicadores del tablero
- Clientes promedio en cola.
- Tiempo promedio en cola.
- Utilización.
- Clientes atendidos y no atendidos.

## Ejecución
1. Abrir `PROYECTO.fsm` en FlexSim 27.0 o una versión compatible.
2. Reiniciar el modelo (*Reset*).
3. Ejecutarlo (*Run*) y revisar los indicadores en el *Dashboard*.

## Integrantes
Shirley Apupalo, Rafaela López, Emanuel Salazar y Jacob Saltos.
