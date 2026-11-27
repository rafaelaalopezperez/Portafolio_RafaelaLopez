$TITLE  RPP-LC: Rural Postman Problem con costos dependientes de la carga
$ONTEXT
 ------------------------------------------------------------------------
 Modelo:      Rural Postman Problem with Load-Dependent Costs (RPP-LC)
 Referencia:  De Santis, Landete, Cabezas, Sanchis y Peiro (2025),
              "A modified single-objective genetic algorithm for solving
              the rural postman problem with load-dependent costs",
              Knowledge-Based Systems 312, 113146. Seccion 2.2.

 Instancia:   Ejemplo ilustrativo del propio articulo (Fig. 1): grafo de
              7 nodos y 11 aristas de longitud 1, con 3 aristas
              requeridas y demandas w = 10, 10 y 100 (Q = 120).
 ------------------------------------------------------------------------
$OFFTEXT

*-------------------------------------------------------------------------
* 1. CONJUNTOS
*-------------------------------------------------------------------------
Sets
   k        periodos (rango holgado para aceptar instancias mayores)  / 0*50 /
   i        nodos del grafo                       / 1*7 /
;
Alias (i,j);
Alias (k,kk);

Sets
   edge(i,j)    "aristas de E, un representante (i<j) por arista"
        / 1.2, 1.3, 2.3, 2.4, 2.5, 3.4, 3.6, 4.5, 4.6, 5.7, 6.7 /

   reqedge(i,j) "aristas requeridas Es (subconjunto de edge)"
        / 2.4, 3.6, 5.7 /

   depot(i)     "nodo deposito"
        / 1 /

   arc(i,j)     "arcos dirigidos de E (ambos sentidos de cada arista)"
   reqarc(i,j)  "arcos dirigidos de Es (ambos sentidos)"

   K0(k)   "periodos habilitados para x: k = 0,...,K"
   Ky(k)   "periodos habilitados para y y t: k = 1,...,K"
   Kf(k)   "periodos habilitados para f: k = 1,...,K+1"
   Kz(k)   "periodos habilitados para z: k = 0,...,K-1"
   Kmid(k) "periodos 1,...,K-1 (para la ecuacion de flujo (14))"
;

* K (numero de aristas requeridas) y su valor K+1, como escalares:
Scalar Kper "K = |Es|" ;
Kper = card(reqedge);

arc(i,j)$(edge(i,j) or edge(j,i))          = yes;
reqarc(i,j)$(reqedge(i,j) or reqedge(j,i)) = yes;

K0(k)$(ord(k)-1 <= Kper)                       = yes;
Ky(k)$(ord(k)-1 >= 1 and ord(k)-1 <= Kper)     = yes;
Kf(k)$(ord(k)-1 >= 1 and ord(k)-1 <= Kper+1)   = yes;
Kz(k)$(ord(k)-1 <= Kper-1)                     = yes;
Kmid(k)$(ord(k)-1 >= 1 and ord(k)-1 <= Kper-1) = yes;

*-------------------------------------------------------------------------
* 2. DATA (parametros del problema)
*-------------------------------------------------------------------------
Parameter d(i,j) "longitud d_e de cada arista (simetrica), d_e = 1 en esta instancia";
d(i,j)$edge(i,j) = 1;
d(j,i)$edge(i,j) = 1;

Parameter w(i,j) "demanda w_e de las aristas requeridas (simetrica)";
w("2","4") = 10;   w("4","2") = 10;
w("3","6") = 10;   w("6","3") = 10;
w("5","7") = 100;  w("7","5") = 100;

Scalar Q "carga inicial del vehiculo = suma de demandas";
Q = sum((i,j)$reqedge(i,j), w(i,j));

Scalar Wcurb "peso vacio (curb weight) del vehiculo, escenario actual" /0/;

Scalar Lb "cota inferior de f_k (L_k)" /0/;
Scalar Ub "cota superior de f_k (U_k)" ;
Ub = Q;

*-------------------------------------------------------------------------
* 3. VARIABLES DE DECISION
*-------------------------------------------------------------------------
Binary Variables
   y(i,j,k)  "=1 si la arista requerida {i,j} se sirve de i a j en el periodo k"
   x(i,j,k)  "=1 si la arista {i,j} se recorre en vacio (deadheading) de i a j en el periodo k"
;
Positive Variables
   f(k)      "carga del vehiculo al comienzo del periodo k"
   t(i,j,k)  "auxiliar: t_e^k = f_k*(y_ij^k+y_ji^k), e=(i,j) requerida"
   z(i,j,k)  "auxiliar: z_e^k = f_(k+1)*(x_ij^k+x_ji^k), e=(i,j) cualquiera"
;
Free Variable
   cost      "costo total del tour RPP-LC"
;

* Restringir cada variable a su dominio valido
y.fx(i,j,k)$(not (reqarc(i,j) and Ky(k)))    = 0;
x.fx(i,j,k)$(not (arc(i,j) and K0(k)))       = 0;
t.fx(i,j,k)$(not (reqedge(i,j) and Ky(k)))   = 0;
z.fx(i,j,k)$(not (edge(i,j) and Kz(k)))      = 0;
f.fx(k)$(not Kf(k))                          = 0;

t.up(i,j,k)$(reqedge(i,j) and Ky(k)) = Ub;
z.up(i,j,k)$(edge(i,j) and Kz(k))    = Ub;
f.up(k)$Kf(k)                        = Ub;

* Ecuacion (13): f_1 = Q  y  f_(K+1) = 0
* Nota: se usa 'eq' en lugar de '=' para evitar advertencias de sintaxis en el condicional.
f.fx(k)$(Kf(k) and (ord(k)-1 eq 1))        = Q;
f.fx(k)$(Kf(k) and (ord(k)-1 eq Kper+1))   = 0;

*-------------------------------------------------------------------------
* 4. FUNCION OBJETIVO Y RESTRICCIONES
*-------------------------------------------------------------------------
Equations
   obj              "funcion objetivo (9)"
   eq1_t_up(i,j,k)  "(1)"
   eq2_t_lo(i,j,k)  "(2)"
   eq3_t_up2(i,j,k) "(3)"
   eq4_t_lo2(i,j,k) "(4)"
   eq5_z_up(i,j,k)  "(5)"
   eq6_z_lo(i,j,k)  "(6)"
   eq7_z_up2(i,j,k) "(7)"
   eq8_z_lo2(i,j,k) "(8)"
   eq10_serv1(i,j)  "(10) cada arista requerida se sirve una unica vez"
   eq11_serv2(k)    "(11) en cada periodo se sirve una unica arista"
   eq12_carga(k)    "(12) evolucion de la carga del vehiculo"
   eq14_flujo(i,k)  "(14) conservacion de flujo, periodos intermedios"
   eq15_flujo0(i,k) "(15) conservacion de flujo, periodo 0 (dinamico)"
   eq16_flujoK(i,k) "(16) conservacion de flujo, periodo K (dinamico)"
   eq17a_depsal(k)  "(17) el deposito se abandona exactamente una vez (dinamico)"
   eq17b_depent(k)  "(17) se regresa al deposito exactamente una vez (dinamico)"
   eq18a_dh(i,j,k)  "(18) solo se puede deadheadear una arista requerida ya servida (sentido i-j)"
   eq18b_dh(i,j,k)  "(18) idem, sentido j-i"
   eq19_unsent(i,j,k) "(19) una arista se deadheadea a lo sumo en un sentido por periodo"
;

obj..
   cost =E=
      sum((i,j,k)$(reqedge(i,j) and Ky(k)),
            d(i,j)*(Wcurb - w(i,j)/2)*(y(i,j,k)+y(j,i,k)) + d(i,j)*t(i,j,k))
    + sum((i,j,k)$(edge(i,j) and K0(k)),
            d(i,j)*Wcurb*(x(i,j,k)+x(j,i,k)))
    + sum((i,j,k)$(edge(i,j) and Kz(k)),
            d(i,j)*z(i,j,k));

* ---- Linealizacion de t_e^k = f_k * (y_ij^k + y_ji^k) ----
eq1_t_up(i,j,k)$(reqedge(i,j) and Ky(k))..
   t(i,j,k) =L= f(k) + Lb*(y(i,j,k)+y(j,i,k)-1);
eq2_t_lo(i,j,k)$(reqedge(i,j) and Ky(k))..
   t(i,j,k) =G= f(k) + Ub*(y(i,j,k)+y(j,i,k)-1);
eq3_t_up2(i,j,k)$(reqedge(i,j) and Ky(k))..
   t(i,j,k) =L= Ub*(y(i,j,k)+y(j,i,k));
eq4_t_lo2(i,j,k)$(reqedge(i,j) and Ky(k))..
   t(i,j,k) =G= Lb*(y(i,j,k)+y(j,i,k));

* ---- Linealizacion de z_e^k = f_(k+1) * (x_ij^k + x_ji^k) ----
eq5_z_up(i,j,k)$(edge(i,j) and Kz(k))..
   z(i,j,k) =L= f(k+1) + Lb*(x(i,j,k)+x(j,i,k)-1);
eq6_z_lo(i,j,k)$(edge(i,j) and Kz(k))..
   z(i,j,k) =G= f(k+1) + Ub*(x(i,j,k)+x(j,i,k)-1);
eq7_z_up2(i,j,k)$(edge(i,j) and Kz(k))..
   z(i,j,k) =L= Ub*(x(i,j,k)+x(j,i,k));
eq8_z_lo2(i,j,k)$(edge(i,j) and Kz(k))..
   z(i,j,k) =G= Lb*(x(i,j,k)+x(j,i,k));

* ---- (10),(11) y (12) ----
eq10_serv1(i,j)$reqedge(i,j)..
   sum(k$Ky(k), y(i,j,k)+y(j,i,k)) =E= 1;

eq11_serv2(k)$Ky(k)..
   sum((i,j)$reqedge(i,j), y(i,j,k)+y(j,i,k)) =E= 1;

eq12_carga(k)$Ky(k)..
   f(k+1) =E= f(k) - sum((i,j)$reqedge(i,j), w(i,j)*(y(i,j,k)+y(j,i,k)));

* ---- (14)-(17): conservacion de flujo CORREGIDAS ----
eq14_flujo(i,k)$Kmid(k)..
   sum(j$reqarc(j,i), y(j,i,k)) + sum(j$arc(j,i), x(j,i,k))
   =E= sum(j$reqarc(i,j), y(i,j,k+1)) + sum(j$arc(i,j), x(i,j,k));

eq15_flujo0(i,k)$((not depot(i)) and (ord(k) eq 1))..
   sum(j$arc(j,i), x(j,i,k))
   =E= sum(j$reqarc(i,j), y(i,j,k+1)) + sum(j$arc(i,j), x(i,j,k));

eq16_flujoK(i,k)$((not depot(i)) and (ord(k) eq Kper+1))..
   sum(j$reqarc(j,i), y(j,i,k)) + sum(j$arc(j,i), x(j,i,k))
   =E= sum(j$arc(i,j), x(i,j,k));

eq17a_depsal(k)$(ord(k) eq 1)..
   sum((i,j)$(depot(i) and arc(i,j)), x(i,j,k))
 + sum((i,j)$(depot(i) and reqarc(i,j)), y(i,j,k+1)) =E= 1;

eq17b_depent(k)$(ord(k) eq Kper+1)..
   sum((i,j)$(depot(i) and reqarc(j,i)), y(j,i,k))
 + sum((i,j)$(depot(i) and arc(j,i)), x(j,i,k)) =E= 1;

* ---- (18) y (19) ----
eq18a_dh(i,j,k)$(reqedge(i,j) and Ky(k))..
   x(i,j,k) =L= sum(kk$(Ky(kk) and ord(kk) < ord(k)), y(i,j,kk)+y(j,i,kk)) + y(j,i,k);

eq18b_dh(i,j,k)$(reqedge(i,j) and Ky(k))..
   x(j,i,k) =L= sum(kk$(Ky(kk) and ord(kk) < ord(k)), y(i,j,kk)+y(j,i,kk)) + y(i,j,k);

eq19_unsent(i,j,k)$(edge(i,j) and K0(k))..
   x(i,j,k) + x(j,i,k) =L= 1;

Model RPPLC /all/;

*-------------------------------------------------------------------------
* 5. RESOLUCION PARA DISTINTOS ESCENARIOS DE PESO VACIO (W)
*-------------------------------------------------------------------------
Set esc "escenarios de peso vacio W" /W0, W10, W100/;
Parameter Wval(esc) /W0 0, W10 10, W100 100/;
Parameter reporte(esc,*) "resumen de resultados por escenario";

loop(esc,
   Wcurb = Wval(esc);
   solve RPPLC using MIP minimizing cost;
   reporte(esc,"W")        = Wcurb;
   reporte(esc,"costo")    = cost.l;
   reporte(esc,"modelstat")= RPPLC.modelstat;
);

display reporte;

Parameter servicio(i,j,k), deadhead(i,j,k);
servicio(i,j,k)$(y.l(i,j,k) > 0.5) = 1;
deadhead(i,j,k)$(x.l(i,j,k) > 0.5) = 1;
display servicio, deadhead;