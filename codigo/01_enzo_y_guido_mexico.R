# ============================================================
# 01 - Los pases de Enzo y Guido Rodríguez contra México
# Enzo reemplazó a Guido a los 57 minutos, con el partido 0-0.
# ============================================================

source("codigo/00_preparar_datos.R")
library(ggsoccer)

pases <- mundial %>%
  filter(partido == 3857289, type.name == "Pass", jugador %in% c("Enzo", "Guido")) %>%
  mutate(
    x_inicio  = map_dbl(location, 1),
    y_inicio  = map_dbl(location, 2),
    x_fin     = map_dbl(pass.end_location, 1),
    y_fin     = map_dbl(pass.end_location, 2),
    resultado = if_else(is.na(pass.outcome.name), "Llegó", "No llegó"),
    jugador   = if_else(jugador == "Enzo", "Enzo Fernández", "Guido Rodríguez")
  )

# ¿Qué parte de los pases salió de campo rival?
pases %>%
  group_by(jugador) %>%
  summarise(pases = n(), en_campo_rival = sum(x_inicio > 60),
            porcentaje = round(100 * mean(x_inicio > 60))) %>%
  print()

# Enzo, antes y después del gol de Messi (minuto 64)
pases %>%
  filter(jugador == "Enzo Fernández") %>%
  mutate(marcador = if_else(minute < 64, "1. Con 0-0", "2. Ganando")) %>%
  group_by(marcador) %>%
  summarise(pases = n(), en_campo_rival = sum(x_inicio > 60),
            porcentaje = round(100 * mean(x_inicio > 60))) %>%
  print()

mapa <- ggplot(pases) +
  annotate_pitch(dimensions = pitch_statsbomb, colour = "grey70", fill = "white") +
  geom_segment(
    aes(x = x_inicio, y = y_inicio, xend = x_fin, yend = y_fin,
        colour = resultado, linetype = resultado),
    linewidth = 0.8,
    arrow = arrow(length = unit(0.18, "cm"), type = "closed")
  ) +
  facet_wrap(~ jugador) +
  scale_colour_manual(values = c("Llegó" = "#257de0", "No llegó" = "#eb6834")) +
  scale_linetype_manual(values = c("Llegó" = "solid", "No llegó" = "dashed")) +
  scale_y_reverse() +
  coord_fixed() +
  theme_pitch() +
  theme(legend.position = "bottom",
        strip.text = element_text(size = 13, face = "bold"),
        plot.title = element_text(size = 16, face = "bold")) +
  labs(
    title    = "Los pases de Enzo y de Guido contra México",
    subtitle = "Argentina ataca hacia la derecha. Guido jugó hasta los 57 minutos; Enzo, desde ahí.",
    colour = NULL, linetype = NULL, caption = "Datos: StatsBomb"
  )

ggsave("graficos/01_enzo_y_guido_mexico.png", mapa,
       width = 11, height = 5.5, dpi = 200, bg = "white")
