# ============================================================
# 03 - Los pases fallados, revisados en video
# Los 23 pases en juego que Enzo y Paredes fallaron fuera del
# último tercio se miraron uno por uno. La clasificación está en
# datos/clasificacion_video.csv.
# ============================================================

source("codigo/00_preparar_datos.R")

video <- read_csv("datos/clasificacion_video.csv", show_col_types = FALSE)

# Cuántos hubo de cada tipo
video %>%
  count(categoria, jugador) %>%
  pivot_wider(names_from = jugador, values_from = n, values_fill = 0) %>%
  print()

# Todos los pases en juego que terminaron fuera del último tercio
totales <- mundial %>%
  filter(type.name == "Pass", is.na(pass.type.name), jugador %in% c("Enzo", "Paredes")) %>%
  mutate(x_fin = map_dbl(pass.end_location, 1)) %>%
  filter(x_fin < 80) %>%
  group_by(jugador) %>%
  summarise(pases = n(), fallados = sum(!is.na(pass.outcome.name)))

# Los despejes y las "otras causas" no son pases fallados de verdad:
# se restan de los fallados y también del total.
excluidos <- video %>%
  group_by(jugador) %>%
  summarise(excluidos = sum(categoria %in% c("Despeje", "Otra cosa")))

totales %>%
  left_join(excluidos, by = "jugador") %>%
  mutate(
    tasa_original  = round(100 * fallados / pases, 1),
    fallos_reales  = fallados - excluidos,
    pases_reales   = pases - excluidos,
    tasa_corregida = round(100 * fallos_reales / pases_reales, 1)
  ) %>%
  glimpse()
