# ============================================================
# 04 - Argentina con y sin Enzo Fernández
# ============================================================

source("codigo/00_preparar_datos.R")

etiqueta <- function(esta) if_else(esta, "Con Enzo", "Sin Enzo")

# Minutos: totales y con el partido empatado
minutos <- reloj %>%
  group_by(enzo = etiqueta(con_enzo)) %>%
  summarise(minutos = n() / 60, minutos_empatado = sum(diferencia == 0) / 60)
print(minutos)

acciones <- mundial %>%
  marcar_presencia("Enzo", "con_enzo") %>%
  marcar_presencia("Julián Álvarez", "con_julian") %>%
  mutate(enzo = etiqueta(con_enzo))

remates <- acciones %>%
  filter(type.name == "Shot", shot.type.name != "Penalty") %>%
  mutate(diferencia = diferencia_antes(partido, momento))

# Remates y goles esperados (xG) cada 90 minutos
resumen <- remates %>%
  group_by(enzo, equipo) %>%
  summarise(remates = n(), xg = sum(shot.statsbomb_xg), .groups = "drop") %>%
  left_join(minutos, by = "enzo") %>%
  mutate(remates_90 = round(remates / minutos * 90, 1),
         xg_90      = round(xg / minutos * 90, 2))
print(select(resumen, enzo, equipo, remates, remates_90, xg_90))

# Lo mismo, solo con el partido empatado. Un equipo que va perdiendo
# ataca más, así que esto compara situaciones más parecidas.
remates %>%
  filter(diferencia == 0) %>%
  count(enzo, equipo, name = "remates") %>%
  left_join(minutos, by = "enzo") %>%
  mutate(remates_90 = round(remates / minutos_empatado * 90, 1)) %>%
  select(enzo, equipo, remates, remates_90) %>%
  print()

# Desde dónde pasaba Argentina
acciones %>%
  filter(type.name == "Pass", equipo == "Argentina") %>%
  mutate(x = map_dbl(location, 1)) %>%
  group_by(enzo) %>%
  summarise(pases = n(), campo_rival = round(100 * mean(x > 60)),
            ultimo_tercio = round(100 * mean(x >= 80))) %>%
  print()

# Julián Álvarez casi no jugó sin Enzo: sus efectos vienen mezclados
minutos_julian <- reloj %>%
  group_by(con_enzo, con_julian) %>%
  summarise(minutos = n() / 60, .groups = "drop")

remates %>%
  filter(equipo == "Argentina") %>%
  count(con_enzo, con_julian, name = "remates") %>%
  right_join(minutos_julian, by = c("con_enzo", "con_julian")) %>%
  mutate(remates = replace_na(remates, 0),
         remates_90 = round(remates / minutos * 90, 1)) %>%
  print()

grafico <- ggplot(resumen, aes(x = equipo, y = remates_90, fill = enzo)) +
  geom_col(position = position_dodge(width = 0.7), width = 0.65) +
  geom_text(aes(label = remates_90), position = position_dodge(width = 0.7),
            vjust = -0.5, size = 4.5) +
  scale_fill_manual(values = c("Con Enzo" = "#257de0", "Sin Enzo" = "#8c8c8c")) +
  scale_y_continuous(limits = c(0, 15)) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top", panel.grid.major.x = element_blank(),
        panel.grid.minor = element_blank(), plot.title = element_text(face = "bold")) +
  labs(
    title    = "Remates cada 90 minutos, con y sin Enzo",
    subtitle = "Con Enzo: 646 minutos. Sin Enzo: 145 minutos.",
    x = NULL, y = NULL, fill = NULL,
    caption = "Mundial 2022, sin penales. Datos: StatsBomb"
  )

ggsave("graficos/04_argentina_con_y_sin_enzo.png", grafico,
       width = 8, height = 5.5, dpi = 200, bg = "white")
