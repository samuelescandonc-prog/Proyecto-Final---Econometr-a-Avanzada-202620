#------------------------------------------------------------------------------#
# 10_diagnosticos.R — Fase 6: diagnósticos adicionales (no cambian la
# especificación principal ni el preregistro). Bracketing DiD / rezago,
# desbalance del HAZ inicial, potencia de la prueba con EF de kabupaten,
# vecinas y número de reportes de precio por comunidad-año.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Salidas: Tablas/fase6_*.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(fixest))
setFixest_notes(FALSE)
b  <- readRDS("02_Bases/base_principal.rds")
pl <- readRDS("02_Bases/base_placebo.rds")
med <- readRDS("02_Bases/haz_mediciones.rds")
X <- c("edad_m97", "mujer", "tam_hogar", "urbano", "madre_mas_primaria", "ln_gpc", "pobre", "comprador_neto",
       "productor_arroz", "electricidad", "agua_tuberia", "via_asfalto", "electricidad_com", "agua_tuberia_com",
       grep("^falta_", names(b), value = TRUE))
F4 <- function(extra = "", fe = "prov") as.formula(paste("dhaz ~ dosis + ln_p1997 +", paste(X, collapse = " + "), extra, "|", fe))
fila <- function(m, nombre, term = "dosis") { ic <- confint(m)[term, ]
  tibble(modelo = nombre, coef = coef(m)[[term]], ee = se(m)[[term]], ic_inf = ic[[1]], ic_sup = ic[[2]], p = pvalue(m)[[term]], n = nobs(m)) }

# [IA] 1. Bracketing (Angrist y Pischke, cap. 5): DiD (EF, columna 4) frente a
# dependencia del rezago (columna 4 + HAZ de 1997) | verificado: reproduce
# −0,320 y −0,210 de las fases 2 y 4
br <- bind_rows(fila(feols(F4(), b, cluster = ~commid97), "DiD / efectos fijos: columna (4)"),
                fila(feols(F4("+ haz97"), b, cluster = ~commid97), "dependencia del rezago: (4) + HAZ de 1997"))
ver(br, "Bracketing: β por +100 % de alza (IC 95 %, EE agrupado por comunidad)")
cat(sprintf("Bajo cualquiera de los dos supuestos, el efecto queda entre %.3f y %.3f (estimaciones puntuales); unión de los IC: [%.3f; %.3f]\n",
            br$coef[1], br$coef[2], min(br$ic_inf), max(br$ic_sup)))
tabla(br, "fase6_bracketing")

# [IA] 2a. Balance del HAZ de 1997 sobre la dosis (EF de provincia) por edad
# (< 24 frente a >= 24 meses) y por método (acostado frente a de pie), con la
# diferencia por interacción | verificado: suma de n = muestra con método
b <- b |> left_join(med |> filter(ola == 1997) |> select(pidlink, medida97 = medida), by = "pidlink") |>
  mutate(menor24 = edad_m97 < 24, acostado = medida97 == "l")
cat(sprintf("\nMétodo en 1997: acostado %d, de pie %d, sin dato %d | < 24 meses: %d (de ellos acostados: %d)\n",
            sum(b$acostado, na.rm = TRUE), sum(!b$acostado, na.rm = TRUE), sum(is.na(b$acostado)), sum(b$menor24), sum(b$menor24 & b$acostado, na.rm = TRUE)))
bal1 <- function(d, nombre, y = "haz97") fila(feols(as.formula(paste(y, "~ dosis | prov")), d, cluster = ~commid97), nombre)
dif <- function(g) fila(feols(as.formula(paste("haz97 ~ dosis + dosis:", g, "+", g, "| prov")), b |> filter(!is.na(.data[[g]])) |>
                                mutate(across(all_of(g), as.numeric)), cluster = ~commid97), paste("diferencia (interacción):", g), paste0("dosis:", g))
bh <- bind_rows(bal1(b, "HAZ 1997, toda la muestra"),
                bal1(filter(b, menor24), "HAZ 1997, < 24 meses"), bal1(filter(b, !menor24), "HAZ 1997, >= 24 meses"), dif("menor24"),
                bal1(filter(b, acostado %in% TRUE), "HAZ 1997, medidos acostados"), bal1(filter(b, acostado %in% FALSE), "HAZ 1997, medidos de pie"), dif("acostado"),
                bal1(pl, "placebo: HAZ 1993, todos", "haz93"), bal1(filter(pl, !en_principal), "placebo: HAZ 1993, sin los 684", "haz93"),
                bal1(filter(pl, !en_principal), "placebo: HAZ 1997, sin los 684"))
ver(bh, "Balance del HAZ inicial sobre la dosis (EF de provincia)"); tabla(bh, "fase6_balance_haz")

# [IA] 2b. Características que fallan en el balance de la fase 3 (p < 0,10),
# con magnitud estandarizada (coef × DE de la dosis / DE de la variable) |
# verificado: mismas cifras que fase3_balance.csv
fb <- read.csv("04_Resultados/Tablas/fase3_balance.csv") |> filter(prueba != "F_conjunta") |>
  mutate(estandarizado = coef * sd(b$dosis) / de, falla_5pct = p < .05) |> filter(p < .10) |>
  select(prueba, coef, ee, p, media, de, estandarizado, falla_5pct) |> arrange(p)
ver(fb, sprintf("Características con p < 0,10 en el balance (DE de la dosis = %.3f; estandarizado = DE de la variable por 1 DE de dosis)", sd(b$dosis)))
tabla(fb, "fase6_balance_fallan")

# [IA] 3. Kabupaten: descomposición de la varianza de la dosis entre las 293
# comunidades (sumas de cuadrados anidadas), comunidades por kabupaten y
# efecto mínimo detectable | verificado: las tres partes suman el total
com <- b |> count(commid97, prov, kabupaten) |> group_by(commid97) |> slice_max(n, n = 1, with_ties = FALSE) |> ungroup() |>
  select(commid97, prov, kab = kabupaten) |> left_join(distinct(b, commid97, dosis), by = "commid97") |>
  group_by(prov) |> mutate(m_p = mean(dosis)) |> group_by(kab) |> mutate(m_k = mean(dosis), n_k = n(), rango_k = max(dosis) - min(dosis)) |> ungroup()
sst <- sum((com$dosis - mean(com$dosis))^2); ssp <- sum((com$m_p - mean(com$dosis))^2)
ssk <- sum((com$m_k - com$m_p)^2); ssw <- sum((com$dosis - com$m_k)^2)
stopifnot(abs(sst - ssp - ssk - ssw) < 1e-8)
kb <- distinct(com, kab, n_k, rango_k)
ch <- read.csv("04_Resultados/Tablas/fase3_choques.csv")
ee_kab <- ch$ee[grepl("kabupaten", ch$prueba)]; ee_prov <- ch$ee[ch$prueba == "columna (4)"]
kd <- tibble(medida = c("comunidades", "kabupaten", "kabupaten_con_2_o_mas_comunidades", "comunidades_en_ellos",
                        "kabupaten_con_2_o_mas_y_dosis_distinta", "comunidades_solas_en_su_kabupaten",
                        "pct_var_entre_provincias", "pct_var_entre_kabupaten_dentro_de_provincia", "pct_var_dentro_de_kabupaten",
                        "ee_beta_EF_provincia", "ee_beta_EF_kabupaten", "MDE_80pct_EF_provincia", "MDE_80pct_EF_kabupaten"),
             valor = c(nrow(com), nrow(kb), sum(kb$n_k >= 2), sum(kb$n_k[kb$n_k >= 2]), sum(kb$n_k >= 2 & kb$rango_k > 1e-9),
                       sum(kb$n_k == 1), 100 * ssp / sst, 100 * ssk / sst, 100 * ssw / sst,
                       ee_prov, ee_kab, 2.80 * ee_prov, 2.80 * ee_kab))
ver(kd, "Kabupaten: descomposición de la varianza de la dosis y potencia"); tabla(kd, "fase6_kabupaten")
cat(sprintf("Con EF de kabupaten, el MDE (80 %% de potencia, α = 5 %%) es %.2f HAZ por +100 %%, %.1f veces |β| = %.3f.\n",
            2.80 * ee_kab, 2.80 * ee_kab / abs(br$coef[1]), abs(br$coef[1])))

# [IA] 4. Vecinas: comunidades de la muestra que comparten kabupaten modal
# (se excluye la propia). Reportes de precio de la construcción principal por
# comunidad-año | verificado: n de vecinas = n_k − 1
vec <- com |> filter(n_k >= 2) |> mutate(vecinas = n_k - 1)
cat(sprintf("\nVecinas: %d comunidades con al menos una vecina; vecinas por comunidad: media %.2f, mediana %.0f, máx %d\n",
            nrow(vec), mean(vec$vecinas), median(vec$vecinas), max(vec$vecinas)))
nr <- b |> distinct(commid97, nrep_1997, nrep_2000) |> pivot_longer(-commid97, names_to = "anio", values_to = "reportes") |>
  mutate(anio = sub("nrep_", "", anio)) |> group_by(anio) |>
  summarise(comunidades = n(), media = mean(reportes), mediana = median(reportes), min = min(reportes), max = max(reportes),
            pct_1_reporte = 100 * mean(reportes == 1), pct_2 = 100 * mean(reportes == 2), pct_3_o_mas = 100 * mean(reportes >= 3))
ver(nr, "Reportes de precio por comunidad-año (construcción principal: calidad media, posyandu + tiendas y mercados)")
tabla(bind_rows(nr, tibble(anio = "vecinas_por_comunidad", comunidades = nrow(vec), media = mean(vec$vecinas),
                           mediana = median(vec$vecinas), min = min(vec$vecinas), max = max(vec$vecinas))), "fase6_reportes_vecinas")
