# ========== PROYECTO FINAL ==========
# Integrantes: Rafaela López, Emanuel Salazar, Jacob Saltos

import pyodbc
import pulp as pl

# ===== RESOLUCIÓN MEDIANTE DSM =====
# 1. CONEXIÓN A SQL SERVER
DATABASE = "PROJECT_OPT_COMBI"
SERVER = r"localhost\SQLEXPRESS"

connection_string = (
    "DRIVER={ODBC Driver 17 for SQL Server};"
    f"SERVER={SERVER};"
    f"DATABASE={DATABASE};"
    "Trusted_Connection=yes;"
)

# Crear conexión:
conn = pyodbc.connect(connection_string)
cursor = conn.cursor()
print("Conexión a SQL Server: OK")

# 2. FUNCIÓN PARA LEER PARÁMETROS DE UNA INSTANCIA
def cargar_instancia(instance_id: int):
    """
    Información de una instancia.
    En términos del problema:
    - Instance: define el “escenario del día” (cuántas ventanillas/máquinas hay, cuánto dura cada período, cuántos períodos hay)
    - Job: define cada trámite/cliente (a qué minuto llega, cuánto dura su atención, cuánto puede esperar)
    Devuelve diccionarios que luego el modelo usará para decidir:
    - a qué minuto empieza cada trabajo (trámite/cliente)
    - cuántas máquinas/ventanillas deben estar activas en cada período
    """
    # 2.1 Leer fila de Instance
    cursor.execute("""
        SELECT num_machines, period_length, num_periods
        FROM Instance
        WHERE instance_id = ?
    """, instance_id)
    row = cursor.fetchone()
    # Si no existe esa instancia:
    if row is None:
        raise ValueError(f"No existe la instancia con id = {instance_id}")

    # num_machines: número máximo de máquinas/ventanillas disponibles
    num_machines = row.num_machines

    # period_length: duración de cada período (por ejemplo 60 minutos por bloque)
    period_length = row.period_length

    # num_periods: cuántos períodos hay en el horizonte (por ejemplo 8 períodos = 8 horas)
    num_periods = row.num_periods
    
    # 2.2 Leer Jobs de esa instancia
    cursor.execute("""
        SELECT job_id, arrival_time, processing_time, max_wait
        FROM Job
        WHERE instance_id = ?
        ORDER BY job_id
    """, instance_id)
    jobs_rows = cursor.fetchall()

    # Si no hay trabajos para ese escenario, el modelo no puede programar nada
    if not jobs_rows:
        raise ValueError(f"La instancia {instance_id} no tiene jobs en la tabla Job")

    # Estructuras del modelo:
    # J: lista de IDs de trabajos; en el contexto, cada job_id es un cliente o trámite
    J = [r.job_id for r in jobs_rows]  # conjunto/lista de jobs

    # arrival[r_i]: minuto en que llega el trabajo i (momento en que el cliente llega al sistema)
    arrival = {r.job_id: r.arrival_time for r in jobs_rows}        # r_i

    # processing[p_i]: minutos que dura atender el trabajo i (tiempo de servicio del trámite)
    processing = {r.job_id: r.processing_time for r in jobs_rows}  # p_i

    # max_wait[d_i]: cuánto puede esperar el trabajo i antes de iniciar (tolerancia máxima de espera)
    max_wait = {r.job_id: r.max_wait for r in jobs_rows}           # d_i

    # 2.3 Calcular último inicio permitido:
    # ℓ_i = r_i + d_i
    # Interpretación: si el cliente llega en r_i y solo puede esperar d_i,
    # entonces el último minuto en que puede empezar a ser atendido es ℓ_i.
    latest_start = {j: arrival[j] + max_wait[j] for j in J}

    print("\n=== Parámetros de la instancia", instance_id, "===")
    print("num_machines =", num_machines)
    print("period_length (minutos) =", period_length)
    print("num_periods =", num_periods)
    print("Jobs          J =", J)
    print("arrival    r_i =", arrival)
    print("processing p_i =", processing)
    print("max_wait   d_i =", max_wait)
    print("latest_start ℓ_i =", latest_start)

    # Devolver los parámetros del modelo:
    return {
        "num_machines": num_machines,
        "period_length": period_length,
        "num_periods": num_periods,
        "J": J,
        "arrival": arrival,
        "processing": processing,
        "max_wait": max_wait,
        "latest_start": latest_start,
    }

# 3. PROBAR LA FUNCIÓN CON UN EJEMPLO CUALQUIERA
if __name__ == "__main__":
    parameters = cargar_instancia(1)

# 4. EJEMPLO 2.5 DEL ARTÍCULO
def DSM(params):
    # Aquí implementamos el modelo DSM (exacto) para programar los trabajos.
    # Decidimos en qué minuto empieza cada trámite/cliente 
    # y cuántas ventanillas/máquinas deben estar activas en cada período.

    # Parámetros desde SQL
    num_machines = params["num_machines"]      # cuántas máquinas/ventanillas hay disponibles como máximo
    period_length = params["period_length"]    # duración de cada período (en minutos)
    num_periods = params["num_periods"]        # cantidad de períodos
    J = params["J"]                            # lista de trabajos (clientes/trámites)
    arrival = params["arrival"]                # r_i: minuto de llegada de cada trabajo
    processing = params["processing"]          # p_i: duración del servicio para cada trabajo
    latest_start = params["latest_start"]      # ℓ_i: último minuto permitido para iniciar

    # Horizonte total en minutos:
    H = num_periods * period_length

    # Lista de minutos del horizonte:
    # Esto representa cada minuto en el que podría haber atención ocurriendo.
    minutos = range(0, H)   # 0, 1, ..., H-1

    # Tiempos de inicio posibles para cada job:
    # Para cada cliente/trámite i, construimos todos los minutos en que podría iniciar,
    # respetando:
    # - que no empiece antes de que llegue el cliente
    # - que no empiece después de su última hora/minuto aceptable
    # - que termine dentro del horizonte total
    start_times = {}
    for i in J:
        posibles = []
        for t in range(arrival[i], latest_start[i] + 1):
            # condición para asegurar que el trámite termine dentro del horizonte
            if t + processing[i] <= H:
                posibles.append(t)
        start_times[i] = posibles

    # Mostrar opciones para entender el “menú de horarios” de cada trabajo
    print("\nTiempos de inicio posibles por job:")
    for i in J:
        print(f"  Job {i}: {start_times[i]}")

    # --- Crear modelo ---
    # Creamos el problema de optimización:
    # Minimizar recursos (máquinas activas por períodos) cumpliendo la atención de todos los trabajos.
    model = pl.LpProblem("Parallel_Machine_Scheduling", pl.LpMinimize)
    
    # x_{i,t}:
    # Variable binaria: vale 1 si el trabajo i inicia exactamente en el minuto t.
    # Interpretación: elegimos “un minuto de inicio” para cada cliente.
    x = {}
    for i in J:
        for t in start_times[i]:
            x[(i, t)] = pl.LpVariable(f"x_{i}_{t}", cat="Binary")

    # m_k:
    # Variable entera: cuántas máquinas/ventanillas estarán activas en el período k.
     # Esto representa recursos “encendidos/operando” en ese bloque de tiempo.
    m = {}
    for k in range(1, num_periods + 1):
        m[k] = pl.LpVariable(f"m_{k}", lowBound=0, upBound=num_machines, cat="Integer")

    # Objetivo:
    # Minimizar el total de máquinas activas sumando todos los períodos.
    # Interpretación: queremos operar con el menor número de ventanillas “abiertas” por período.
    model += pl.lpSum(m[k] for k in m), "Total_machine_periods"

    # 1) Cada job empieza exactamente una vez:
    # Asegura que cada cliente/trámite sea atendido UNA sola vez en todo el día/horizonte.
    for i in J:
        model += pl.lpSum(x[(i, t)] for t in start_times[i]) == 1, f"job_once_{i}"

    # 2) Capacidad minuto a minuto:
    # En cada minuto u, contamos cuántos trabajos están siendo atendidos al mismo tiempo.
    # Eso no puede ser mayor que las máquinas activas del período donde cae ese minuto.
    for u in minutos:
        # Identificamos en qué período cae el minuto u (periodos empiezan en 1)
        k = u // period_length + 1

        activos = []
        for i in J:
            for t in start_times[i]:
                # El trabajo i está activo en el minuto u si:
                # empezó en t y todavía no termina (t <= u < t + duración)
                if t <= u < t + processing[i]:
                    activos.append(x[(i, t)])

        # Si hay trabajos que podrían estar activos, ponemos la regla de capacidad
        if activos:
            model += pl.lpSum(activos) <= m[k], f"cap_minuto_{u}"

    # 3) m_k no puede superar el máximo de máquinas:
    # No podemos utilizar más ventanillas de las que existen físicamente.
    for k in range(1, num_periods + 1):
        model += m[k] <= num_machines, f"max_machines_period_{k}"

    # Resolver:
    # CBC busca la mejor combinación de inicios (x) y máquinas por período (m) que minimice el objetivo.
    solver = pl.PULP_CBC_CMD(msg=True)
    model.solve(solver)

    # Reporte de solución:
    print("\nEstado de solución:", pl.LpStatus[model.status])
    print("Valor óptimo (machine-periods):", pl.value(model.objective))

    # Interpretar solución:
    # Mostramos el horario elegido para cada trabajo (el minuto donde x_{i,t} quedó en 1).
    print("\nPrograma de trabajos:")
    for i in J:
        for t in start_times[i]:
            if pl.value(x[(i, t)]) > 0.5:
                start = t
                end = t + processing[i]
                print(f"  Job {i} inicia en t={start} y termina en t={end}")

    # Mostramos cuántas máquinas se “abren” en cada período según la solución óptima.
    print("\nMáquinas activas por período:")
    for k in range(1, num_periods + 1):
        print(f"  Período {k}: m_k = {pl.value(m[k])}")

if __name__ == "__main__":
    # Aquí ejecutamos el modelo DSM con la instancia 2 (Ejemplo 2.5)
    params = cargar_instancia(2)
    DSM(params)
    
# ===== RESOLUCIÓN MEDIANTE LA HEURÍSTICA FEASIBILITY PUMP ===== 
# EJEMPLO 2.5 DEL ARTÍCULO
def FEASIBILITY_PUMP(params):
    # Aquí implementamos una versión simple de Feasibility Pump (1 iteración).
    # Idea: primero resolvemos una versión “suavizada” del problema (permitiendo decisiones fraccionarias),
    # y luego “empujamos” esa solución hacia una decisión final entera (un inicio exacto por trabajo).
    num_machines = params["num_machines"]
    period_length = params["period_length"]
    num_periods = params["num_periods"]
    J = params["J"]
    arrival = params["arrival"]
    processing = params["processing"]
    latest_start = params["latest_start"]

    # Horizonte total en minutos
    H = num_periods * period_length
    minutos = range(0, H)

    # Tiempos de inicio posibles para cada job (mismas opciones de horarios)
    start_times = {}
    for i in J:
        posibles = []
        for t in range(arrival[i], latest_start[i] + 1):
            # que el job termine dentro del horizonte
            if t + processing[i] <= H:
                posibles.append(t)
        start_times[i] = posibles

    print("\nTiempos de inicio posibles por job:")
    for i in J:
        print(f"  Job {i}: {start_times[i]}")

    # --- Crear modelo ---
    model = pl.LpProblem("Parallel_Machine_Scheduling_FP", pl.LpMinimize)
    
    # x_{i,t} en Feasibility Pump:
    # Aquí NO obligamos a que sea 0 o 1.
    # Permitimos que sea un valor entre 0 y 1.
    # Interpretación: el modelo puede “repartir” la decisión entre varios minutos mientras decide,
    # y luego nosotros redondeamos para escoger un minuto definitivo.
    x = {}
    for i in J:
        for t in start_times[i]:
            x[(i, t)] = pl.LpVariable(
                f"x_{i}_{t}",
                lowBound=0,
                upBound=1,
                cat="Continuous" # FP: antes era Binary; ahora es continuo = relajación LP
            )

    # m_k igual: cuántas máquinas/ventanillas activas por período
    m = {}
    for k in range(1, num_periods + 1):
        m[k] = pl.LpVariable(f"m_{k}", lowBound=0, upBound=num_machines, cat="Integer")

    # Objetivo igual: minimizar máquinas activas por período
    model += pl.lpSum(m[k] for k in m), "Total_machine_periods"

    # 1) Cada job “se asigna” una sola vez en total (aunque ahora puede ser fraccionario):
    # Esto asegura que, sumando todas las opciones, el trabajo queda completamente programado.
    for i in J:
        model += pl.lpSum(x[(i, t)] for t in start_times[i]) == 1, f"job_once_{i}"

    # 2) Capacidad minuto a minuto:
    # Aunque x sea fraccionario, el modelo mantiene la idea de no exceder la capacidad.
    for u in minutos:
        k = u // period_length + 1 # periodo (1-based) al que pertenece el minuto u
        activos = []
        for i in J:
            for t in start_times[i]:
                # el job i está activo en el minuto u si t <= u < t + p_i
                if t <= u < t + processing[i]:
                    activos.append(x[(i, t)])
        if activos:
            model += pl.lpSum(activos) <= m[k], f"cap_minuto_{u}"

    # 3) No abrir más máquinas de las disponibles, es decir,  m_k no puede superar el máximo de máquinas
    for k in range(1, num_periods + 1):
        model += m[k] <= num_machines, f"max_machines_period_{k}"

    # FEASIBILITY PUMP – ITERACIÓN 1
    # Paso 1: resolver la relajación (permitiendo fracciones)
    solver = pl.PULP_CBC_CMD(msg=True)
    model.solve(solver)

    print("\n[FP] Estado de la relajación LP:", pl.LpStatus[model.status])
    print("[FP] Valor óptimo LP (machine-periods):", pl.value(model.objective))

    # Paso 2: redondeo de la solución fraccionaria
    # Tomamos la salida fraccionaria y elegimos un minuto definitivo por trabajo.
    # Guardamos cuánto “peso” asignó el modelo a cada opción (i,t).
    x_frac = {(i, t): pl.value(x[(i, t)]) for i in J for t in start_times[i]}

    # Para cada trabajo, escogemos el minuto con mayor valor en la relajación
    # (es decir, el minuto que el modelo “prefirió” más).
    x_int = {}
    for i in J:
        mejor_t = max(start_times[i], key=lambda tt: x_frac[(i, tt)])
        for t in start_times[i]:
            x_int[(i, t)] = 1 if t == mejor_t else 0

    # Paso 3: interpretar y calcular el costo de la solución ENTERA x_int
    # (ya no es fraccionario: cada trabajo tiene un único minuto de inicio)
    print("\n[FP] Programa de trabajos después del redondeo:")
    for i in J:
        for t in start_times[i]:
            if x_int[(i, t)] == 1:
                start = t
                end = t + processing[i]
                print(f"  Job {i} inicia en t={start} y termina en t={end}")

    # Cálculo de máquinas activas por período a partir del plan entero x_int:
    # Aquí contamos la “carga máxima” simultánea dentro de cada período,
    # y eso nos dice cuántas ventanillas necesitamos tener activas en ese período.
    mk = {k: 0 for k in range(1, num_periods + 1)}
    for k in range(1, num_periods + 1):
        mins_k = [u for u in minutos if (u // period_length + 1) == k]
        max_carga = 0
        for u in mins_k:
            carga_u = 0
            for i in J:
                for t in start_times[i]:
                    if x_int[(i, t)] == 1 and t <= u < t + processing[i]:
                        carga_u += 1
            max_carga = max(max_carga, carga_u)
        mk[k] = max_carga
    # costo_fp:
    # Suma de máquinas activas por período (machine-periods) para el plan entero obtenido por FP.
    costo_fp = sum(mk[k] for k in mk)
    print("\n[FP] Máquinas activas por período (a partir de x_int):")
    for k in range(1, num_periods + 1):
        print(f"  Período {k}: m_k = {mk[k]}")
    print("\n[FP] Costo total (machine-periods) de la solución entera (Feasibility Pump 1 iteración) =", costo_fp)

if __name__ == "__main__":
    # Ejecutamos Feasibility Pump para la instancia 2 (Ejemplo 2.5)
    params = cargar_instancia(2)
    FEASIBILITY_PUMP(params)