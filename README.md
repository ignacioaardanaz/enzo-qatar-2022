# ¿Cuánto cambió Argentina con Enzo Fernández?

Un análisis del Mundial de Qatar 2022 con datos abiertos de StatsBomb, R y revisión en video.

**[Leer el artículo completo](ARTICULO.md)**

**Resultado principal:** con Enzo Fernández en la cancha, Argentina remató 12,3 veces cada 90 minutos, contra 5,0 sin él. La diferencia se mantiene al mirar solo los minutos empatados, pero los datos no permiten atribuirla solo a su ingreso.

![Remates cada 90 minutos, con y sin Enzo](graficos/04_argentina_con_y_sin_enzo.png)

## Qué se encontró

La hipótesis inicial comparaba a Fernández con Leandro Paredes y Guido Rodríguez, que ocupaban su posición.

| Hipótesis: Fernández... | Resultado | Dato (Fernández / Paredes) |
|---|---|---|
| Se mueve por más zonas | Respaldada | Pases desde 23 / 18 zonas, de 24 |
| Asume más riesgo con sus pases | Respaldada | 24,6% / 17,1% al último tercio |
| Pierde menos pelotas | Rechazada | 13,6 / 6,2 cada 100 pases |
| Da más pases hacia adelante | Sin evidencia a favor | 62,8% / 68,8% |
| Pisa más el área | Datos insuficientes | |

**Lo que cambió con el video.** Los datos mostraban que Fernández fallaba más del doble que Paredes fuera del último tercio (5,9% contra 2,3%). Al mirar esos 23 pases uno por uno, 6 de los suyos eran despejes y otro no falló por él. Sin esos casos, su tasa baja a 3,8%, y la diferencia deja de ser concluyente.

![Zonas desde donde pasaba cada uno](graficos/02_zonas_enzo_y_paredes.png)

## Cómo leer estos resultados

Muestran cosas que pasaron juntas, no que una haya causado la otra:

- Julián Álvarez casi no jugó sin Fernández, así que sus efectos están mezclados.
- También cambiaron otros titulares y los rivales.
- Argentina jugó solo 145 minutos sin Fernández, casi todos contra Arabia Saudita y México.
- La clasificación de los videos la hizo una sola persona, y las categorías se ajustaron después de la primera revisión.

## Cómo correrlo

1. Descargá el proyecto (botón verde **Code**, después **Download ZIP**) y descomprimilo.
2. Abrí `enzo-qatar-2022.Rproj` con RStudio.
3. Instalá los paquetes, una sola vez:

   ```r
   install.packages(c("tidyverse", "jsonlite", "ggsoccer"))
   ```

4. Corré cualquiera de los archivos numerados, por ejemplo:

   ```r
   source("codigo/04_equipo_con_y_sin_enzo.R")
   ```

Hace falta internet, porque los partidos se bajan de StatsBomb.

| Archivo | Qué hace |
|---|---|
| `codigo/00_preparar_datos.R` | Baja los partidos y calcula minutos, cambios y marcador |
| `codigo/01_enzo_y_guido_mexico.R` | Pases de Fernández y Rodríguez contra México |
| `codigo/02_enzo_y_paredes.R` | Zonas, riesgo y pérdidas de Fernández y Paredes |
| `codigo/03_pases_fallados_video.R` | Pases fallados, antes y después del video |
| `codigo/04_equipo_con_y_sin_enzo.R` | El equipo con y sin Fernández |
| `codigo/05_intervalos_de_confianza.R` | Incertidumbre de cada comparación |
| `datos/clasificacion_video.csv` | Clasificación de los 23 pases revisados |

## Créditos

![Hudl StatsBomb](graficos/logo_statsbomb.png)

- **Datos:** [StatsBomb Open Data](https://github.com/statsbomb/open-data). Los datos de los partidos no se incluyen acá: se bajan de su repositorio.
- **Autor:** Ignacio Ardanaz, estudiante de la Licenciatura en Economía (UBA). La pregunta, las hipótesis y la revisión en video son propias.
- **Asistencia:** el código, los cálculos y parte de la redacción se hicieron con ayuda de Claude, un modelo de inteligencia artificial, como parte de mi aprendizaje de R.
