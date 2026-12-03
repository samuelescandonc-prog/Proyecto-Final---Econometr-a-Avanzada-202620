#------------------------------------------------------------------------------#
# utilidades.R — Funciones comunes que cargan los scripts numerados (no se
# corre sola: 00_main.R solo ejecuta los archivos que empiezan con dos dígitos).
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#------------------------------------------------------------------------------#

suppressPackageStartupMessages({library(haven); library(dplyr); library(tidyr)})
CRUDOS <- "01_Datos/01_Crudos"

# [IA] Lee un .dta de RAND sin etiquetas y pasa a NA los faltantes que los
# archivos comunitarios de 1997 (formato 104) traen como 1,75e+100 |
# verificado: en pos_h de 1997 había 8.269 celdas así; tras leer, max < 1e90
leer <- function(ola, carpeta, archivo) {
  d <- zap_labels(read_dta(file.path(CRUDOS, ola, carpeta, paste0(archivo, ".dta"))))
  d[] <- lapply(d, function(x) if (is.numeric(x)) replace(x, x > 1e90, NA) else x)
  d
}

# [IA] Winsorización en p1/p99 (cortes calculados sobre x) | verificado: mín/máx = cortes
wins <- function(x, p = c(.01, .99)) { q <- quantile(x, p, na.rm = TRUE); pmin(pmax(x, q[1]), q[2]) }

# [IA] Guarda una tabla en 04_Resultados/Tablas con 6 decimales (para comparar
# corridas byte a byte) | verificado: dos corridas dan el mismo archivo
tabla <- function(d, nombre) {
  d[] <- lapply(d, function(x) if (is.numeric(x)) round(x, 6) else x)
  write.csv(d, file.path("04_Resultados/Tablas", paste0(nombre, ".csv")), row.names = FALSE)
  invisible(d)
}

# [IA] Imprime en el log una tabla completa | verificado: visible en 07_Log
ver <- function(d, titulo = NULL) { if (!is.null(titulo)) cat("\n--", titulo, "--\n"); print(as.data.frame(d), row.names = FALSE) }
