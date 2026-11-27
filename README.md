# Portafolio de Investigación de Operaciones y Optimización

Repositorio con proyectos académicos y técnicos enfocados en **optimización no lineal**, **optimización combinatoria**, **optimización numérica** y **modelización / simulación** aplicados a logística, cadena de suministro, programación de operaciones y análisis de sistemas.

---

## Estructura del repositorio

Portafolio_RL/

├── README.md

├── requirements.txt

├── OPTIMIZACION_NO_LINEAL/

├── OPTIMIZACION_COMBINATORIA/

├── OPTIMIZACION_NUMERICA/

└── MODELIZACION/

---

## Carpetas y proyectos

| Carpeta | Enfoque y técnicas | Herramientas |
| :--- | :--- | :--- |
| `OPTIMIZACION_NO_LINEAL/` | Modelos de ruteo y optimización con estructuras no lineales, costos lineales por tramos y restricciones de ruteo. | GAMS |
| `OPTIMIZACION_COMBINATORIA/` | Problemas combinatorios de asignación y secuenciación de trabajos (*Job* / *Instance*), DSM y *Feasibility Pump*. | Python (`pulp`, `pandas`, `pyodbc`), SQL Server |
| `OPTIMIZACION_NUMERICA/` | Optimización continua y ajuste de modelos mediante diferenciación automática, gradiente, método de Newton y *Trust Region*. | Python (`numpy`, `autograd`, `pandas`, `pyodbc`), SQL Server |
| `MODELIZACION/` | Modelización de sistemas y simulación de procesos y flujos operativos. | FlexSim |

---

## Instalación y ejecución

### Modelos en GAMS (`OPTIMIZACION_NO_LINEAL/`)
1. Asegúrate de tener **GAMS** instalado con un *solver* compatible según el modelo y tu licencia.
2. Abre el archivo `.gms` en GAMS Studio o ejecútalo desde terminal con el comando `gams nombre_del_modelo.gms`.

### Scripts en Python (`OPTIMIZACION_COMBINATORIA/` y `OPTIMIZACION_NUMERICA/`)
1. Instala las dependencias ejecutando `pip install numpy autograd pandas pyodbc pulp` en tu terminal.
2. Verifica la configuración de conexión a **SQL Server** (`SERVER`, `DATABASE` y credenciales o autenticación) y las tablas requeridas antes de ejecutar cada script.

### Simulación y modelización (`MODELIZACION/`)
* Abre el archivo del modelo con la versión correspondiente de **FlexSim** para revisar la lógica del sistema, parámetros y resultados.

---

## Notas

* Revisa rutas locales, cadenas de conexión a bases de datos y nombres de archivos antes de ejecutar en otro equipo.
* No se incluyen datos sensibles ni información confidencial.

---

## Autoría

**Rafaela Arianna López Pérez**  
Enfoque en Logística y Transporte, Investigación de Operaciones y Modelado Analítico.
