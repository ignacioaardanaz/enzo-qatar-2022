# ============================================================
# 05 - Intervalos de confianza (95%)
# Los conteos salen de los archivos 02, 03 y 04.
#
# Los intervalos suponen que las acciones son independientes entre sí.
# En el fútbol suelen darse en rachas (remate, rebote, otro remate),
# así que la incertidumbre real probablemente sea mayor.
# ============================================================

# Diferencia entre dos porcentajes. Si el intervalo incluye el 0,
# no se puede afirmar que haya diferencia.
comparar_porcentajes <- function(que, casos_a, total_a, casos_b, total_b) {
  prueba <- prop.test(c(casos_a, casos_b), c(total_a, total_b), correct = FALSE)
  data.frame(
    comparacion = que,
    diferencia  = round(100 * (casos_a / total_a - casos_b / total_b), 1),
    desde       = round(100 * prueba$conf.int[1], 1),
    hasta       = round(100 * prueba$conf.int[2], 1)
  )
}

print(rbind(
  comparar_porcentajes("Pases al último tercio",      105, 426, 36,  211),
  comparar_porcentajes("Pases hacia adelante",        295, 470, 165, 240),
  comparar_porcentajes("Pérdidas cada 100 pases",     64,  470, 15,  240),
  comparar_porcentajes("Fallos después del video",    12,  314, 4,   175)
))

# Cociente entre dos tasas (cuántas veces más seguido pasa algo).
# Si el intervalo incluye el 1, no se puede afirmar que haya diferencia.
comparar_tasas <- function(que, casos_a, minutos_a, casos_b, minutos_b) {
  prueba <- poisson.test(c(casos_a, casos_b), c(minutos_a, minutos_b))
  data.frame(
    comparacion = que,
    cociente    = round(unname(prueba$estimate), 2),
    desde       = round(prueba$conf.int[1], 2),
    hasta       = round(prueba$conf.int[2], 2)
  )
}

print(rbind(
  comparar_tasas("Remates de Argentina, con y sin Enzo", 88, 646.4, 8, 144.6),
  comparar_tasas("Remates del rival, con y sin Enzo",    36, 646.4, 7, 144.6),
  comparar_tasas("Remates de Argentina, empatando",      41, 257.2, 3, 76.6)
))
