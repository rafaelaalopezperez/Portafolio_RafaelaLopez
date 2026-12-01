# Portafolio de Investigación de Operaciones y Optimización

Proyectos académicos de **modelización del transporte**, **optimización combinatoria**, **optimización numérica**, **optimización no lineal y estocástica** y **simulación matemática**, aplicados a logística, cadena de suministro, programación de operaciones y líneas de espera.

---

## Proyectos

| Materia / carpeta | Proyecto | Técnicas | Herramientas |
| :--- | :--- | :--- | :--- |
| [Modelización del Transporte](MODELIZACION/) | Ruteo periódico de vehículos (PVRP) y Rural Postman Problem con costos dependientes de la carga (RPP-LC) | Programación entera mixta, restricciones MTZ, linealización | GAMS |
| [Optimización Combinatoria](OPTIMIZACION_COMBINATORIA/) | Programación de atención en colas bancarias | Modelo DSM, máquinas paralelas, *Feasibility Pump* | Python (`pulp`, `pyodbc`), SQL Server |
| [Optimización Numérica](OPTIMIZACION_NUMERICA/) | Modelo predictivo de precios en la industria cosmética | Regresión, Newton, *Trust Region*, descenso del gradiente | Python (`numpy`, `pandas`, `autograd`, `pyodbc`), SQL Server |
| [Optimización No Lineal y Estocástica](OPTIMIZACION_NO_LINEAL/) | Simulación de líneas de espera | Simulación de eventos discretos con tiempos exponenciales | FlexSim |
| [Simulación](SIMULACION/) | Simulación de la compra diaria de pitahayas con demanda incierta | Simulación Monte Carlo, modelo del vendedor de periódicos (inventario de un periodo) | C#, Windows Forms |

---

## Estructura del repositorio

```text
Portafolio_RafaelaLopez/
├── README.md
├── MODELIZACION/
├── OPTIMIZACION_COMBINATORIA/
├── OPTIMIZACION_NO_LINEAL/
├── OPTIMIZACION_NUMERICA/
└── SIMULACION/
```

Cada carpeta tiene su propio `README.md` con el problema, los datos y las instrucciones de ejecución.

---

## Requisitos

| Herramienta | Uso |
| :--- | :--- |
| GAMS con un *solver* MIP | Modelos de transporte |
| Python 3 | Optimización combinatoria y numérica |
| SQL Server y ODBC Driver 17 | Datos de los scripts en Python |
| FlexSim 27.0 | Modelo de simulación |

Dependencias de Python:

```bash
pip install numpy pandas autograd pyodbc pulp
```

---

## Notas

- Antes de ejecutar en otro equipo, revisa las cadenas de conexión y los nombres de las bases de datos.
- Las bases de datos no se incluyen en el repositorio.

---

## Autoría

**Rafaela Arianna López Pérez**
Enfoque en Logística y Transporte, Investigación de Operaciones y Modelado Analítico.

Los integrantes de los proyectos grupales se indican en el README de cada carpeta.
