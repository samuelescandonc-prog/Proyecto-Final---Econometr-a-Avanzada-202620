#------------------------------------------------------------------------------#
# 08_robustez.R — Fase 4: robustez de la especificación (4) (un cambio a la
# vez), agrupamiento alternativo (kabupaten; provincia con wild cluster
# bootstrap) y heterogeneidad preregistrada (05_Bitacora/preregistro.md).
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Salidas: Tablas/fase4_robustez.csv, fase4_wild_provincia.csv, fase4_heterogeneidad.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(fixest))
setFixest_notes(FALSE)
b <- readRDS("02_Bases/base_principal.rds")
X <- c("edad_m97", "mujer", "tam_hogar", "urbano", "madre_mas_primaria", "ln_gpc", "pobre", "comprador_neto",
       "productor_arroz", "electricidad", "agua_tuberia", "via_asfalto", "electricidad_com", "agua_tuberia_com",
       grep("^falta_", names(b), value = TRUE))
F4 <- function(x = X, extra = "") as.formula(paste("dhaz ~ dosis + ln_p1997 +", paste(x, collapse = " + "), extra, "| prov"))
fila <- function(m, nombre, d, coef = "dosis") tibble(variante = nombre, beta = coef(m)[[coef]], ee = se(m)[[coef]],
                                                      p = pvalue(m)[[coef]], n = nobs(m), comunidades = n_distinct(d$commid97))
est <- function(d, nombre, ...) fila(feols(F4(...), d, cluster = ~commid97), nombre, d)

# [IA] Robustez, un cambio a la vez frente a la columna (4) | verificado: n de
# cada variante; la principal reproduce −0,320 (0,143)
con <- function(v, lnp = NULL) { d <- b |> mutate(dosis = .data[[v]]); if (!is.null(lnp)) d$ln_p1997 <- log(d[[lnp]]); filter(d, !is.na(dosis)) }
rob <- bind_rows(
  est(b, "principal (4)"),
  est(con("dosis_cruda"), "dosis sin winsorizar"),
  est(con("dosis_kg"), "dosis solo con precios en kg (ln P1997 de la principal)"),
  est(con("dosis_i_mediana_todos", "p1997_i_mediana_todos"), "construcción (i): mediana de todos los reportes"),
  est(con("dosis_ii_por_fuente_comun", "p1997_ii_por_fuente_comun"), "construcción (ii): por fuente común"),
  est(filter(b, !dhaz_mayor_3), "sin |ΔHAZ| > 3"),
  fila(feols(F4(), b, cluster = ~commid97, weights = ~pw00usxa), "con pesos de la evaluación de salud 2000 (pw00usxa)", b),
  est(b, "con el HAZ de 1997 como control", extra = "+ haz97"),
  est(filter(b, !fecha_inconsistente), "sin fechas de nacimiento inconsistentes (> 3 meses)"))

# [IA] Agrupamiento alternativo: kabupaten (modal de cada comunidad, para que
# las comunidades queden anidadas) | verificado: número de conglomerados >= 30
kab_com <- b |> count(commid97, kabupaten) |> group_by(commid97) |> slice_max(n, n = 1, with_ties = FALSE) |> ungroup() |> select(commid97, kab_com = kabupaten)
b <- b |> left_join(kab_com, by = "commid97")
m4 <- feols(F4(), b, cluster = ~commid97)
mk <- feols(F4(), b, cluster = ~kab_com)
rob <- bind_rows(rob, fila(mk, sprintf("EE agrupados por kabupaten (%d conglomerados)", n_distinct(b$kab_com)), b))
ver(rob, "Robustez de la columna (4) (β por +100 %)"); tabla(rob, "fase4_robustez")

# [IA] Provincia: 13 conglomerados son pocos para la aproximación asintótica;
# wild cluster bootstrap restringido (WCR, H0: β = 0, pesos de Webb, 9.999
# réplicas). Por FWL: d~ = dosis residualizada sobre controles + EF; y* =
# ajuste restringido + w_g·residuo restringido; β* = d~'y*/d~'d~ y el EE
# agrupado se calcula con los residuos M·y* − d~·β*, todo vectorizado |
# verificado: con los datos observados, β y EE coinciden con feols (stopifnot)
mp <- feols(F4(), b, cluster = ~prov)
Z <- model.matrix(as.formula(paste("~ ln_p1997 +", paste(X, collapse = " + "), "+ factor(prov)")), b)
qz <- qr(Z); M <- function(Y) Y - qr.fitted(qz, Y)
dt <- M(b$dosis); y <- b$dhaz; g <- as.integer(factor(b$prov)); G <- max(g); n <- nrow(b)
k <- qz$rank + 1 - (G - 1)  # los EF de provincia, anidados en el conglomerado, no cuentan en K (igual que fixest); no afecta el p del bootstrap
ee_cl <- function(U, bet) { S <- rowsum(dt * U, g); sqrt(G / (G - 1) * (n - 1) / (n - k) * colSums(S^2)) / sum(dt^2) }
b_obs <- sum(dt * M(y)) / sum(dt^2); u_obs <- M(y) - dt * b_obs; t_obs <- b_obs / ee_cl(matrix(u_obs), b_obs)
stopifnot(abs(b_obs - coef(mp)[["dosis"]]) < 1e-8, abs(t_obs - tstat(mp)[["dosis"]]) < 1e-6)
yr <- qr.fitted(qz, y); er <- y - yr                                 # modelo restringido (β = 0)
webb <- c(-sqrt(1.5), -1, -sqrt(.5), sqrt(.5), 1, sqrt(1.5))
B <- 9999; tb <- numeric(0)
for (lote in split(seq_len(B), ceiling(seq_len(B) / 1000))) {
  W <- matrix(sample(webb, G * length(lote), replace = TRUE), G)
  MY <- M(yr + er * W[g, , drop = FALSE])
  bb <- colSums(dt * MY) / sum(dt^2)
  tb <- c(tb, bb / ee_cl(MY - outer(dt, bb), bb))
}
p_wild <- mean(abs(tb) >= abs(t_obs))
wild <- tibble(metodo = c("EE agrupados por provincia, t(G-1)", "wild cluster bootstrap WCR (Webb, 9.999)"),
               beta = b_obs, ee = se(mp)[["dosis"]], t = t_obs, p = c(pvalue(mp)[["dosis"]], p_wild), conglomerados = G, replicas = c(NA, B))
ver(wild, "Inferencia con 13 provincias"); tabla(wild, "fase4_wild_provincia")

# [IA] Heterogeneidad preregistrada: una interacción a la vez, moderador con
# sus NA originales (sale de X su versión imputada), Holm con m = 6 |
# verificado: lista y reglas idénticas a 05_Bitacora/preregistro.md
mods <- list(H1_edad_0a2 = c("menor3", NA), H2_mujer = c("mujer", "mujer"), H3_pobre = c("pobre_mod", "pobre"),
             H4_urbano = c("urbano_mod", "urbano"), H5_madre_mas_primaria = c("madre_mas_primaria_mod", "madre_mas_primaria"),
             H6_comprador_neto = c("comprador_neto_mod", "comprador_neto"))
b <- b |> mutate(menor3 = edad_m97 < 36)
het <- bind_rows(lapply(names(mods), function(h) {
  v <- mods[[h]][1]; x <- setdiff(X, mods[[h]][2])
  d <- b |> filter(!is.na(.data[[v]])) |> mutate(G1 = as.numeric(.data[[v]]))
  m <- feols(as.formula(paste("dhaz ~ dosis + dosis:G1 + G1 + ln_p1997 +", paste(x, collapse = " + "), "| prov")), d, cluster = ~commid97)
  V <- vcov(m); b1 <- coef(m)[["dosis"]] + coef(m)[["dosis:G1"]]
  tibble(hipotesis = h, moderador = v, interaccion = coef(m)[["dosis:G1"]], ee_int = se(m)[["dosis:G1"]], p_int = pvalue(m)[["dosis:G1"]],
         beta_G0 = coef(m)[["dosis"]], ee_G0 = se(m)[["dosis"]], beta_G1 = b1,
         ee_G1 = sqrt(V["dosis", "dosis"] + V["dosis:G1", "dosis:G1"] + 2 * V["dosis", "dosis:G1"]),
         n = nobs(m), n_G1 = sum(d$G1), comunidades = n_distinct(d$commid97))
})) |> mutate(p_holm = p.adjust(p_int, "holm"), distinta_de_cero_holm = p_holm < 0.05)
ver(het, "Heterogeneidad preregistrada (G1 = grupo con el atributo; Holm m = 6)"); tabla(het, "fase4_heterogeneidad")
