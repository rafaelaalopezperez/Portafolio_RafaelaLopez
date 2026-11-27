$title PVRP (Period Vehicle Routing Problem) - Caso Ecuador (Guayaquil + 10 ciudades)

* ==========================================
* 1. DEFINICION DE CONJUNTOS (INDICES)
* ==========================================
Sets
    i       "Todos los nodos (GYE = Deposito, resto = clientes)" / GYE, ATF, BAB, CUE, MAC, MCH, MIL, QUE, STO, TUA, UIO /
    t       "Dias del horizonte de planificacion (Lunes a Viernes)" / d1, d2, d3, d4, d5/
    r       "Patrones de visita disponibles (combinacion de dias segun frecuencia)" / r1, r2, r3, r4, r5, r6, r7 /
    k       "Vehiculos disponibles"                              / v1, v2, v3 / ;

Alias (i, j);

* Subconjuntos para separar deposito de clientes
Sets
    dep(i)  "Deposito"   / GYE /
    c(i)    "Clientes"   / ATF, BAB, CUE, MAC, MCH, MIL, QUE, STO, TUA, UIO / ;

* ==========================================
* 2. PARAMETROS Y DATOS
* ==========================================

* Matriz de distancias euclidianas d_ij (en grados, sobre lon/lat)
Table dist(i, j) "Matriz de distancias / costos entre nodos"
              GYE       ATF       BAB       CUE       MAC       MCH       MIL       QUE       STO       TUA       UIO
    GYE       0.00    271.13     72.44    193.05    387.14    183.39     46.37    168.32    272.70    657.05    423.67
    ATF     280.18      0.00    197.19    313.01    566.73    362.98    235.08    227.47    205.98    383.43    150.06
    BAB      71.73    197.39      0.00    217.65    411.74    207.99     46.27    104.25    212.45    584.50    351.12
    CUE     193.66    305.59    217.81      0.00    364.64    168.53    171.78    320.57    428.77    691.51    458.13
    MAC     386.87    557.37    411.03    364.05      0.00    217.04    364.99    513.78    621.98    943.28    709.91
    MCH     183.64    354.14    207.80    169.55    217.67      0.00    161.77    310.55    418.75    740.05    506.68
    MIL      46.16    226.46     45.96    171.66    365.74    161.99      0.00    148.71    256.91    612.37    379.00
    QUE     168.76    228.82    105.35    321.11    515.19    311.44    149.72      0.00    103.00    495.47    276.87
    STO     272.95    199.22    211.21    426.96    621.05    417.30    255.58    102.65      0.00    392.22    173.62
    TUA     665.04    381.75    583.16    697.87    951.58    747.83    619.94    494.39    390.47      0.00    235.75
    UIO     432.99    149.70    351.12    465.83    719.54    515.79    387.89    278.17    174.25    237.79      0.00 ;

* Demanda semanal de cada cliente - Hoja "Clientes"
Parameter d(i) "Demanda de cada cliente (unidades por visita)" /
    ATF   22
    BAB   14
    CUE   28
    MAC   10
    MCH   24
    MIL   16
    QUE   15
    STO   20
    TUA   12
    UIO   32
/ ;

* Frecuencia de visita requerida por cliente (visitas/semana) 
Parameter f(i) "Frecuencia de visita requerida (visitas por semana)" /
    ATF   2
    BAB   1
    CUE   3
    MAC   1
    MCH   2
    MIL   2
    QUE   1
    STO   2
    TUA   1
    UIO   3
/ ;

Scalar Q "Capacidad maxima de cada vehiculo" / 100 / ;

* Matriz A_patron(t, r): 1 si el patron r cubre el dia t 
Table A_patron(t, r) "Definicion de patrones de visita (dias activos)"
           r1   r2   r3   r4   r5   r6   r7
    d1     1    0    0    1    0    1    1
    d2     0    0    0    0    1    0    0
    d3     0    1    0    0    0    1    1
    d4     0    0    0    1    0    0    0
    d5     0    0    1    0    1    0    1 ;

* Matriz Alpha(i, r): 1 si el patron r es valido para el cliente i (segun su frecuencia f_i)
Table Alpha(i, r) "Patrones permitidos para cada cliente"
           r1   r2   r3   r4   r5   r6   r7
    ATF    0    0    0    1    1    1    0
    BAB    1    1    1    0    0    0    0
    CUE    0    0    0    0    0    0    1
    MAC    1    1    1    0    0    0    0
    MCH    0    0    0    1    1    1    0
    MIL    0    0    0    1    1    1    0
    QUE    1    1    1    0    0    0    0
    STO    0    0    0    1    1    1    0
    TUA    1    1    1    0    0    0    0
    UIO    0    0    0    0    0    0    1 ;

* ==========================================
* 3. VARIABLES
* ==========================================
Variables
    Z "Costo total de transporte (Distancia total recorrida)" ;

Binary Variables
    x(i, j, k, t) "1 si el vehiculo k viaja del nodo i al j el dia t"
    y(i, r)       "1 si al cliente i se le asigna el patron de visita r" ;

* Variable continua para la eliminacion de subtoures (Formulacion MTZ)
Positive Variable
    u(i, k, t) "Secuencia de visita del cliente i por el vehiculo k el dia t" ;

* ==========================================
* 3.1 LIMPIEZA DE VARIABLES NO UTILIZADAS
* ==========================================
* Fijar a cero los patrones no permitidos y la seleccion del deposito para limpiar la matriz
y.fx(dep(i), r) = 0 ;
y.fx(c(i), r)$(Alpha(i,r) = 0) = 0 ;

* ==========================================
* 4. ECUACIONES / RESTRICCIONES
* ==========================================
Equations
    Obj                  "Funcion Objetivo: Minimizar costo total de transporte"
    AsignarPatron(i)     "Cada cliente debe elegir exactamente 1 patron permitido"
    VisitaRequerida(i,t) "Relaciona la visita del cliente en el dia t con el patron elegido"
    FlujoEntrada(i,k,t)  "Grado de entrada = Grado de salida para clientes"
    SaleDeposito(k,t)    "Un vehiculo sale a lo sumo 1 vez del deposito por dia"
    RegresaDeposito(k,t) "Si sale del deposito debe regresar"
    Capacidad(k,t)       "Respetar la capacidad del vehiculo en el dia t"
    MTZ(i,j,k,t)         "Eliminacion de subtoures (Miller-Tucker-Zemlin)" ;

* --- Definicion de Restricciones ---

* Funcion Objetivo: Suma de distancias recorridas por todos los vehiculos en todos los dias
Obj ..
    Z =e= sum((i, j, k, t)$(not sameas(i,j)), dist(i,j) * x(i,j,k,t)) ;

* 1. Cada cliente debe seleccionar EXACTAMENTE UN patron de visita valido
AsignarPatron(c(i)) ..
    sum(r$Alpha(i,r), y(i,r)) =e= 1 ;

* 2. Si el patron r asignado al cliente i opera en el dia t, un vehiculo debe llegar a i ese dia
VisitaRequerida(c(i), t) ..
    sum((j, k)$(not sameas(j,i)), x(j,i,k,t)) =e= sum(r$Alpha(i,r), A_patron(t,r) * y(i,r)) ;

* 3. Conservacion de flujo: Si un vehiculo llega a un cliente, debe salir de el
FlujoEntrada(c(i), k, t) ..
    sum(j$(not sameas(j,i)), x(j,i,k,t)) =e= sum(j$(not sameas(i,j)), x(i,j,k,t)) ;

* 4. Restriccion de salida: Cada vehiculo sale del deposito maximo 1 vez por dia
SaleDeposito(k, t) ..
    sum(c(j), x('GYE',j,k,t)) =l= 1 ;
    
* NUEVO:
RegresaDeposito(k,t) ..
    sum(c(i), x(i,'GYE',k,t)) =e= sum(c(j), x('GYE',j,k,t));

* 5. Restriccion de Capacidad por vehiculo y dia
Capacidad(k, t) ..
    sum(c(i), d(i) * sum(j$(not sameas(j,i)), x(j,i,k,t))) =l= Q ;

* 6. Eliminacion de Subtoures
MTZ(i,j,k,t)$(c(i) and c(j) and not sameas(i,j))..
    u(i,k,t) - u(j,k,t) + card(c) * x(i,j,k,t) =l= card(c) - 1 ;

* Setear limites superiores para la variable auxiliar MTZ
* u.up(c(i), k, t) = card(c) ;
u.lo(c,k,t) = 1;
u.up(c,k,t) = card(c);

* ==========================================
* 5. MODELO Y RESOLUCION
* ==========================================
Model PVRP /all/ ;

* Resolver como un problema de Programacion Entera Mixta (MIP)
option optcr = 0.02, reslim = 300 ;
Solve PVRP using MIP minimizing Z;

* ==========================================
* 6. MOSTRAR RESULTADOS
* ==========================================
* Mostrar unicamente los arcos activos para mayor legibilidad en el reporte
Parameter rutas_activas(i,j,k,t);
rutas_activas(i,j,k,t)$(x.l(i,j,k,t) > 0.5) = 1;

Display Z.l, y.l, rutas_activas ;
