# ============================================================
# 00 - Preparar los datos
# Baja los 7 partidos de Argentina y arma las tablas que usan
# los demás archivos. No hace falta correrlo aparte: cada
# archivo lo llama al principio con source().
# ============================================================

library(tidyverse)
library(jsonlite)

# Los partidos y su número en los datos abiertos de StatsBomb
partidos <- tibble(
  partido = c(3857300, 3857289, 3857264, 3869151, 3869321, 3869519, 3869685),
  rival   = c("Arabia Saudita", "México", "Polonia", "Australia",
              "Países Bajos", "Croacia", "Francia")
)

# Recibe el número de un partido y devuelve su tabla de acciones
leer_partido <- function(numero) {
  direccion <- paste0(
    "https://raw.githubusercontent.com/statsbomb/open-data/master/data/events/",
    numero, ".json"
  )
  fromJSON(direccion, flatten = TRUE) %>%
    select(period, minute, second, team.name, player.name, type.name, location,
           pass.end_location, pass.outcome.name, pass.type.name,
           ball_receipt.outcome.name, shot.type.name, shot.outcome.name,
           shot.statsbomb_xg, substitution.replacement.name) %>%
    mutate(partido = numero)
}

# Todas las acciones, sin la tanda de penales (período 5).
# "momento" ordena las acciones: primero el período, después el segundo.
mundial <- map(partidos$partido, leer_partido) %>%
  bind_rows() %>%
  filter(period < 5) %>%
  mutate(
    momento = period * 100000 + minute * 60 + second,
    equipo  = if_else(team.name == "Argentina", "Argentina", "Rival"),
    jugador = case_when(
      equipo == "Argentina" & str_detect(player.name, "Enzo")    ~ "Enzo",
      equipo == "Argentina" & str_detect(player.name, "Paredes") ~ "Paredes",
      equipo == "Argentina" & str_detect(player.name, "Guido")   ~ "Guido"
    )
  )

# ---- Quién estaba en la cancha ------------------------------
# Para un jugador, devuelve cuándo entró y cuándo salió en cada partido.
# Si fue titular, entró en el momento 0. Si terminó jugando, salió en Inf.
# Los titulares se reconocen porque participan sin haber entrado por un cambio.
entrada_y_salida <- function(nombre) {
  mundial %>%
    filter(equipo == "Argentina") %>%
    group_by(partido) %>%
    summarise(
      jugo    = any(str_detect(player.name, nombre), na.rm = TRUE),
      cambio  = min(momento[str_detect(substitution.replacement.name, nombre) %in% TRUE], Inf),
      salida  = min(momento[type.name == "Substitution" &
                              str_detect(player.name, nombre) %in% TRUE], Inf)
    ) %>%
    mutate(entrada = case_when(
      cambio < Inf ~ cambio,
      jugo         ~ 0,
      TRUE         ~ Inf
    )) %>%
    select(partido, entrada, salida)
}

# Agrega una columna que dice si el jugador estaba (TRUE) o no (FALSE)
marcar_presencia <- function(tabla, nombre, columna) {
  tabla %>%
    left_join(entrada_y_salida(nombre), by = "partido") %>%
    mutate("{columna}" := momento >= entrada & momento < salida) %>%
    select(-entrada, -salida)
}

# ---- Cómo iba el partido ------------------------------------
# +1 por cada gol argentino, -1 por cada gol rival
goles <- mundial %>%
  filter((type.name == "Shot" & shot.outcome.name %in% "Goal") |
           type.name == "Own Goal For") %>%
  transmute(partido, momento_gol = momento,
            valor = if_else(equipo == "Argentina", 1, -1))

# Diferencia de gol justo antes de cada momento
diferencia_antes <- function(partido_x, momento_x) {
  map2_dbl(partido_x, momento_x, function(p, m) {
    sum(goles$valor[goles$partido == p & goles$momento_gol < m])
  })
}

# ---- El reloj -----------------------------------------------
# Una fila por cada segundo jugado. Contar filas y dividir por 60
# da los minutos, con adicionados y alargues incluidos.
reloj <- mundial %>%
  group_by(partido, period) %>%
  summarise(inicio = min(momento), fin = max(momento) - 1, .groups = "drop") %>%
  mutate(momento = map2(inicio, fin, seq)) %>%
  unnest(momento) %>%
  select(partido, period, momento) %>%
  marcar_presencia("Enzo", "con_enzo") %>%
  marcar_presencia("Paredes", "con_paredes") %>%
  marcar_presencia("Julián Álvarez", "con_julian") %>%
  mutate(diferencia = diferencia_antes(partido, momento))
