# ============================================================
# 02 - Enzo Fernández y Leandro Paredes, los 7 partidos
# ============================================================

source("codigo/00_preparar_datos.R")
library(ggsoccer)

# Minutos jugados
reloj %>%
  summarise(enzo = sum(con_enzo) / 60, paredes = sum(con_paredes) / 60,
            juntos = sum(con_enzo & con_paredes) / 60) %>%
  print()

pases <- mundial %>%
  filter(type.name == "Pass", jugador %in% c("Enzo", "Paredes")) %>%
  mutate(
    x_inicio = map_dbl(location, 1),
    y_inicio = map_dbl(location, 2),
    x_fin    = map_dbl(pass.end_location, 1)
  )

# Pases hacia adelante (todos los pases)
pases %>%
  group_by(jugador) %>%
  summarise(pases = n(), hacia_adelante = round(100 * mean(x_fin > x_inicio), 1)) %>%
  print()

# Pases en juego dirigidos al último tercio. "En juego" deja afuera tiros
# libres, laterales, saques y pases que nacen de una recuperación o un corte.
pases %>%
  filter(is.na(pass.type.name)) %>%
  group_by(jugador) %>%
  summarise(pases = n(), al_ultimo_tercio = round(100 * mean(x_fin >= 80), 1)) %>%
  print()

# Pérdidas: pases fallados, malos controles y pelotas quitadas
mundial %>%
  filter(jugador %in% c("Enzo", "Paredes")) %>%
  group_by(jugador) %>%
  summarise(
    pases    = sum(type.name == "Pass"),
    perdidas = sum((type.name == "Pass" & !is.na(pass.outcome.name)) |
                     type.name %in% c("Miscontrol", "Dispossessed")),
    cada_100_pases = round(100 * perdidas / pases, 1)
  ) %>%
  print()

# Zonas: la cancha dividida en 24 cuadrados de 20 x 20
zonas <- pases %>%
  mutate(zona = paste(pmin(x_inicio %/% 20, 5), pmin(y_inicio %/% 20, 3)))

zonas %>%
  group_by(jugador) %>%
  summarise(zonas_usadas = n_distinct(zona),
            maximo_en_una = round(100 * max(table(zona)) / n(), 1)) %>%
  print()

# Enzo dio más pases, así que era esperable que tocara más zonas.
# Para comparar en igualdad, se toman 2.000 muestras al azar de sus pases,
# del mismo tamaño que los de Paredes, y se cuentan las zonas de cada una.
set.seed(2022)
zonas_enzo <- zonas$zona[zonas$jugador == "Enzo"]
n_paredes  <- sum(zonas$jugador == "Paredes")
muestras   <- replicate(2000, n_distinct(sample(zonas_enzo, n_paredes)))
print(quantile(muestras, c(0.05, 0.5, 0.95)))

mapa <- ggplot(pases, aes(x = x_inicio, y = y_inicio)) +
  geom_bin_2d(aes(fill = after_stat(density)),
              breaks = list(x = seq(0, 120, 20), y = seq(0, 80, 20))) +
  annotate_pitch(dimensions = pitch_statsbomb, colour = "grey40", fill = NA) +
  facet_wrap(~ jugador) +
  scale_fill_gradient(low = "#eaf2fc", high = "#1c5cab", labels = scales::percent) +
  scale_y_reverse() +
  coord_fixed() +
  theme_pitch() +
  theme(legend.position = "bottom", legend.key.width = unit(1.5, "cm"),
        strip.text = element_text(size = 13, face = "bold"),
        plot.title = element_text(size = 16, face = "bold")) +
  labs(
    title    = "¿Desde dónde pasaba cada uno?",
    subtitle = "Parte de los pases de cada jugador por zona. Argentina ataca hacia la derecha.",
    fill = NULL, caption = "Mundial 2022, 7 partidos. Datos: StatsBomb"
  )

ggsave("graficos/02_zonas_enzo_y_paredes.png", mapa,
       width = 11, height = 5.5, dpi = 200, bg = "white")
