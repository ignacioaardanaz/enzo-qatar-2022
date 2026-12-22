# ¿Cuánto cambió Argentina con Enzo Fernández? Un análisis del Mundial de Qatar 2022

¿Realmente mejoró la Selección argentina con el ingreso de Enzo Fernández? En este proyecto busco responderlo con datos.

## Contexto

Enzo Fernández comenzó el Mundial 2022 como suplente. Ingresó en el segundo tiempo de los dos primeros partidos y fue titular desde el tercero hasta la final.

El partido contra México resume el interés del caso. Reemplazó a Guido Rodríguez a los 57 minutos, con el marcador 0-0, y siete minutos después Lionel Messi abrió el resultado. En ese lapso, 11 de los 13 pases de Fernández se originaron en campo rival. Tras el gol fueron 4 de 15.

A simple vista, el impacto de Enzo parece inmediato. En este trabajo intento complementar esa sensación con estadística, para respaldarla o desmentirla.

## Hipótesis

La hipótesis de partida, formulada antes de consultar los datos, comparaba a Fernández con los mediocampistas que ocupaban su posición. El contraste principal es con Leandro Paredes, porque Guido Rodríguez disputó un solo partido.

| Hipótesis inicial: Fernández… | Resultado |
|---|---|
| Se mueve por más zonas | Respaldada |
| Asume más riesgo con sus pases | Respaldada |
| Pierde menos pelotas | Rechazada |
| Da más pases hacia adelante | Sin evidencia a favor |
| Pisa más el área | Datos insuficientes |

## Dos perfiles distintos en el mediocampo

Fernández distribuyó sus pases por casi toda la cancha, mientras que Paredes concentró los suyos en el centro. Al dividir el campo en 24 zonas, el primero registró pases en 23 y el segundo en 18. La diferencia persiste al igualar la cantidad de pases de ambos jugadores.

![Distribución de los pases de Fernández y Paredes por zona](graficos/02_zonas_enzo_y_paredes.png)

| Indicador | Fernández | Paredes | Diferencia (IC 95%) |
|---|---|---|---|
| Pases dirigidos al último tercio | 24,6% | 17,1% | +7,6 puntos (1,1 a 14,1) |
| Pases hacia adelante | 62,8% | 68,8% | −6,0 puntos (−13,3 a 1,3) |
| Pérdidas cada 100 pases | 13,6 | 6,2 | +7,4 (3,0 a 11,7) |

El intervalo de los pases hacia adelante incluye el cero. Por lo tanto, no puede afirmarse que uno de los dos haya sido más vertical que el otro.

## Las pérdidas, revisadas en video

Fernández perdió más pelotas que Paredes, pero buena parte de la brecha en los pases fallados se explica por acciones que no eran pases en sentido estricto. Para comprobarlo, se revisaron en video los 23 pases en juego que ambos fallaron fuera del último tercio.

| Clasificación | Fernández | Paredes |
|---|---|---|
| Pase arriesgado | 3 | 0 |
| Error bajo presión | 6 | 1 |
| Error sin presión | 3 | 3 |
| Despeje | 6 | 0 |
| Otra causa | 1 | 0 |
| **Total** | **19** | **4** |

Antes de la revisión, la tasa de fallo era de 5,9% para Fernández y 2,3% para Paredes. Al excluir los despejes y las otras causas, la de Fernández baja a 3,8% (12 de 314) y la de Paredes se mantiene en 2,3% (4 de 175). Con tan pocos casos, la diferencia restante no es estadísticamente concluyente.

## El equipo con y sin Fernández

Argentina remató 2,5 veces más seguido con Fernández que sin él (IC 95%: 1,2 a 5,9). Los remates recibidos fueron similares en ambos casos: 5,0 y 4,4 cada 90 minutos.

![Remates cada 90 minutos con y sin Enzo Fernández](graficos/04_argentina_con_y_sin_enzo.png)

| Indicador de Argentina | Con Fernández | Sin Fernández |
|---|---|---|
| Goles esperados (xG) cada 90 | 1,27 | 0,57 |
| Pases desde campo rival | 49% | 41% |
| Pases desde el último tercio | 25% | 17% |
| Remates cada 90, con el partido empatado | 14,3 | 3,5 |

Los goles esperados (xG) estiman la probabilidad de que cada remate termine en gol. La última fila controla por el resultado parcial, ya que un equipo en desventaja tiende a atacar más. La brecha se mantiene, aunque se apoya en solo 3 remates en 77 minutos sin Fernández.

## Limitaciones del proyecto

Los resultados describen una asociación, no un efecto causal. Cuatro motivos impiden aislar el aporte de Fernández:

- **Coincidencia con Julián Álvarez.** Prácticamente no jugó sin Fernández, por lo que sus efectos no pueden separarse por completo. En los 130 minutos con Fernández y sin Álvarez, Argentina remató 16,6 veces cada 90. El dato es compatible con un aporte propio de Fernández, pero no lo demuestra.
- **Otros cambios simultáneos.** También variaron otros titulares y los rivales.
- **Muestra reducida.** Argentina jugó 145 minutos sin Fernández, casi todos contra Arabia Saudita y México.
- **Supuestos estadísticos.** Los intervalos suponen acciones independientes entre sí. Como en el fútbol suelen darse en rachas, la incertidumbre real probablemente sea mayor.

## Conclusión

El ingreso de Fernández coincidió con una Argentina más ofensiva, que remató más y jugó más cerca del arco rival sin recibir muchos más remates. Su perfil fue más móvil y arriesgado que el de Paredes, aunque no más seguro con la pelota.

El trabajo también deja una enseñanza metodológica: la revisión en video cambió la lectura de una estadística que, por sí sola, llevaba a una conclusión equivocada.

## Datos y método

- **Fuente:** [datos abiertos de StatsBomb](https://github.com/statsbomb/open-data), 7 partidos de Argentina en Qatar 2022. Procesamiento en R.
- **Minutos:** incluyen tiempo adicionado y alargues. Fernández jugó 646 y Paredes 260, de los cuales 177 fueron compartidos.
- **Exclusiones:** la tanda de penales en todo el análisis, y los penales en remates y xG.
- **Pases en juego:** excluyen tiros libres, laterales, saques y pases originados en una recuperación o un corte. Se usan para los pases al último tercio y para la revisión en video. Los demás indicadores incluyen todos los pases.
- **Último tercio:** los últimos 40 de los 120 puntos de largo de la cancha.
- **Pérdidas:** pases fallados, malos controles y pelotas quitadas por un rival.
- **Intervalos de confianza:** diferencia de proporciones para los pases y cociente de tasas de Poisson para los remates.
- **Video:** la clasificación la hizo una sola persona, y las categorías se ajustaron después de la primera revisión. Los pases fallados en el último tercio no se revisaron.
- **Asistencia:** el código, los cálculos y la redacción contaron con ayuda de Claude, un modelo de inteligencia artificial.

![Logo de Hudl StatsBomb](graficos/logo_statsbomb.png)
