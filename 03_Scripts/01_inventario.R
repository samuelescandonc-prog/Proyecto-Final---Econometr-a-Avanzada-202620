#------------------------------------------------------------------------------#
# 01_inventario.R — Inventario de 01_Datos/ y Recursos/, y comprobación de que
# existen los módulos y variables de la IFLS que usará el análisis.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Entrada: 01_Datos/01_Crudos (solo lectura). Salida: solo el log (consola).
#------------------------------------------------------------------------------#

suppressPackageStartupMessages(library(haven))
crudos <- "01_Datos/01_Crudos"

# [IA] Cuenta .dta y archivos por ola y carpeta | verificado: contra `find` en la terminal
cat("== 1. Inventario de 01_Datos/01_Crudos ==\n")
for (ola in sprintf("IFLS%d", 1:5)) {
  for (d in list.dirs(file.path(crudos, ola), recursive = FALSE)) {
    f <- list.files(d, recursive = TRUE)
    cat(sprintf("%-6s %-26s %4d .dta | %4d archivos\n", ola, basename(d),
                sum(grepl("\\.dta$", f)), length(f)))
  }
}
cat("Otros en 01_Datos:", paste(list.files("01_Datos", recursive = TRUE)[
  !grepl("^01_Crudos/IFLS", list.files("01_Datos", recursive = TRUE))], collapse = ", "), "\n")

# [IA] Lista los scripts del curso | verificado: contra `ls Recursos`
cat("\n== 2. Recursos/ ==\n")
r <- list.files("Recursos")
cat(sprintf("%-28s %4d líneas\n", r, sapply(file.path("Recursos", r), function(x) length(readLines(x, warn = FALSE)))), sep = "")

# [IA] Lee solo los nombres de columnas (n_max = 0) de cada módulo previsto e
# imprime las variables que se planea usar | verificado: nombres faltantes se
# marcan con "FALTA" y se revisan a mano
cat("\n== 3. Módulos y variables previstos ==\n")
modulos <- list(
  # ola, carpeta, archivo, variables que se planea usar
  list("IFLS3", "Household Data", "ptrack", c("pidlink","hhid97","pid97","hhid93","pid93","member93","member97","member00","age_93","age_97","sex","bth_day","bthmonth","bth_year","pw00usxa","pwt00la")),
  list("IFLS3", "Household Data", "htrack", c("hhid00","hhid97","hhid93","commid93","commid97","commid00","result97","result00")),
  list("IFLS3", "Household Data", "bus2_1", c("hhid00","pid00","pidlink","us04","us04x","us05","us17bmtb")),
  list("IFLS3", "Household Data", "bus1_1", c("hhid00","pid00","pidlink","us02day","us02mth","us02yr","us17day","us17mth","us17yr")),
  list("IFLS2", "Household Data", "bus_1",  c("hhid97","pid97","pidlink","us04","us04x","us05","us17day","us17mth","us17yr")),
  list("IFLS2", "Household Data/hh97bk", "bk_ar1", c("hhid97","pid97","pidlink","ar01a","ar02b","ar07","ar10","ar11","ar16")),
  list("IFLS2", "Household Data/hh97bk", "bk_sc",  c("hhid97","sc01","sc02","sc03","sc05","mover97")),
  list("IFLS2", "Household Data/hh97bk", "bk_cov", c("hhid97","ivwmth1","ivwyr1")),
  list("IFLS2", "Household Data/hh97b1", "b1_ks1", c("hhid97","ks1type","ks02","ks03")),
  list("IFLS2", "Household Data/hh97b1", "b1_ks2", c("hhid97","ks2type","ks06")),
  list("IFLS2", "Household Data/hh97b1", "b1_ks3", c("hhid97","ks3type","ks08","ks09")),
  list("IFLS2", "Household Data/hh97b2", "b2_kr",  c("hhid97","kr03","kr13","kr20")),
  list("IFLS1", "Household Data", "bukcca2", c("hhid93","pid93","pidlink","person","ca09day","ca09mth","ca09yr","ca10","ca11")),
  list("IFLS1", "Household Data", "bukksc1", c("hhid93","commid93","sc01","sc02","sc05")),
  list("IFLS2", "Community Data", "pos_h",   c("fcode","htype","h01","h01x","h02")),
  list("IFLS2", "Community Data", "pos",     c("fcode","commid97")),
  list("IFLS2", "Community Data", "bk2_hpj", c("commid97","hpj1type","hpj3type","hpj5","hpj6","hpj7","hpj8")),
  list("IFLS2", "Community Data", "bk2",     c("commid97")),
  list("IFLS2", "Community Data", "bk1",     c("commid97")),
  list("IFLS2", "Community Data", "bk1_e2",  c("commid97","e2type")),
  list("IFLS3", "Community Data", "pos_h",   c("fcode","commid00","htype","h01","h01x","h02")),
  list("IFLS3", "Community Data", "bk2_hpj", c("commid00","hpj1type","hpj3type","hpj5","hpj13","hpj21")),
  list("IFLS3", "Community Data", "bk2",     c("commid00"))
)
for (m in modulos) {
  ruta <- list.files(file.path(crudos, m[[1]], m[[2]]), pattern = paste0("^", m[[3]], "\\.dta$"),
                     full.names = TRUE, ignore.case = TRUE)
  if (!length(ruta)) { cat(sprintf("%s/%s: ARCHIVO FALTA\n", m[[1]], m[[3]])); next }
  nm <- names(read_dta(ruta[1], n_max = 0))
  ok <- m[[4]] %in% tolower(nm)
  cat(sprintf("%s/%-8s %4d vars | previstas: %s\n", m[[1]], m[[3]], length(nm),
              paste0(m[[4]], ifelse(ok, "", " (FALTA)"), collapse = ", ")))
}
