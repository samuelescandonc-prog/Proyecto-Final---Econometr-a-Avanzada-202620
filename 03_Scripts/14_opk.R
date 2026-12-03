#------------------------------------------------------------------------------#
# 14_opk.R — Cobertura del arroz subsidiado (OPK) en 2000 según el alza del
# precio. Comprueba si el programa, posterior al tratamiento, llegó más donde
# el arroz subió más (lo que sesgaría β hacia cero).
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Datos (codebook ifls2000_hhd_B1.cbk): b1_ksr1 (un registro por hogar con el
# módulo; ksr11a = compró en un mercado subsidiado en los últimos 12 meses) y
# b1_ksr4 (ksr2type B = arroz; ksr11 1 = compró el ítem en los últimos 12 meses;
# ksr11b = vendedores, respuesta múltiple: A = BULOG/DOLOG, B = otra institución
# del gobierno, C = no gubernamental).
# Salida: Tablas/fase9_opk.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(fixest))
setFixest_notes(FALSE)

# [IA] Hogar de 2000: compró arroz subsidiado (cualquier vendedor) y a una
# entidad del gobierno (vendedor A o B); los hogares con el módulo que no
# compraron en un mercado subsidiado no aparecen en b1_ksr4 y valen 0 |
# verificado: 10.259 hogares, 3.403 compraron arroz subsidiado, 3.198 al gobierno
k1 <- leer("IFLS3", "Household Data", "b1_ksr1")
k4 <- leer("IFLS3", "Household Data", "b1_ksr4") |> filter(ksr2type == "B")
hog <- k1 |> select(hhid00) |>
  left_join(k4 |> transmute(hhid00, opk = ksr11 %in% 1, gob = ksr11 %in% 1 & grepl("[AB]", ksr11b)), by = "hhid00") |>
  mutate(across(c(opk, gob), ~ coalesce(.x, FALSE)))
stopifnot(!anyDuplicated(hog$hhid00))
cat(sprintf("Hogares en 2000 con el módulo: %d | compraron arroz subsidiado: %d | a una entidad del gobierno: %d\n",
            nrow(hog), sum(hog$opk), sum(hog$gob)))

# [IA] Niños de la muestra principal y su hogar de 2000 (ptrack) | verificado:
# los 2.472 tienen hogar de 2000 con el módulo (stopifnot)
b <- readRDS("02_Bases/base_principal.rds") |>
  left_join(leer("IFLS3", "Household Data", "ptrack") |> select(pidlink, hhid00), by = "pidlink") |>
  left_join(hog, by = "hhid00") |> mutate(across(c(opk, gob), as.numeric))
stopifnot(!anyNA(b$opk), nrow(b) == 2472)

# [IA] Modelo lineal de probabilidad sobre la dosis, EF de provincia, EE
# agrupados por comunidad | verificado: reproduce la corrida del 1-dic-2026
# (13:28) al sexto decimal
fila <- function(f, nombre, y) { m <- feols(as.formula(f), b, cluster = ~commid97)
  tibble(modelo = nombre, coef = coef(m)[["dosis"]], ee = se(m)[["dosis"]], p = pvalue(m)[["dosis"]],
         n = nobs(m), comunidades = n_distinct(b$commid97), media = mean(b[[y]])) }
op <- bind_rows(fila("opk ~ dosis | prov", "Compró arroz subsidiado (cualquier vendedor)", "opk"),
                fila("opk ~ dosis + pobre + urbano + ln_gpc | prov", "Ídem, con pobre, urbano y ln gasto de 1997", "opk"),
                fila("gob ~ dosis | prov", "Compró arroz subsidiado a una entidad del gobierno", "gob"))
ver(op, "Cobertura del arroz subsidiado (OPK) en 2000 sobre la dosis (MCO lineal de probabilidad, por +100 %)")
tabla(op, "fase9_opk")
