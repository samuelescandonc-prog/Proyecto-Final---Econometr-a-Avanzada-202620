#------------------------------------------------------------------------------#
# 12_interaccion_exposicion.R — Fase 7: ¿es mayor el daño del alza en los
# hogares que dependían más del arroz comprado? Interacción dosis × E1 en
# (a), (b) y (c) (preregistro, adición del 1-dic-2026), efectos por grupo,
# magnitud, placebo de la interacción, robustez y balance (supuesto S7).
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# E1 centrada en su media y en unidades de 10 puntos porcentuales (e1c). Prueba
# principal (una sola, α = 0,05): dosis × e1c en (c). EE agrupados por comunidad.
# Salidas: Tablas/fase7_interaccion.csv, fase7_grupos.csv, fase7_magnitud.csv, fase7_balance.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(fixest))
setFixest_notes(FALSE)
b <- readRDS("02_Bases/base_principal.rds") |> left_join(readRDS("02_Bases/exposicion.rds"), by = "pidlink")
X <- c("edad_m97", "mujer", "tam_hogar", "urbano", "madre_mas_primaria", "ln_gpc", "pobre", "comprador_neto",
       "productor_arroz", "electricidad", "agua_tuberia", "via_asfalto", "electricidad_com", "agua_tuberia_com",
       grep("^falta_", names(b), value = TRUE))
Xh <- setdiff(X, c("via_asfalto", "electricidad_com", "agua_tuberia_com"))  # con EF de comunidad, las X de comunidad quedan absorbidas
M_E1 <- mean(b$E1, na.rm = TRUE)
b <- b |> mutate(e1c = (E1 - M_E1) / 0.10, cn = as.numeric(comprador_neto_mod),
                 pobre = as.numeric(pobre), urbano = as.numeric(urbano))  # 0/1: mismas estimaciones, nombres de coeficientes simples
cat(sprintf("Muestra: %d niños; con E1: %d (sin E1: %d); media de E1 = %.4f (centrado de e1c)\n", nrow(b), sum(!is.na(b$E1)), sum(is.na(b$E1)), M_E1))
MOD <- "+ dosis:pobre + dosis:urbano + dosis:ln_gpc"
fm <- function(e, esp, xs = X, extra = "") {
  rhs <- switch(esp, a = paste("dosis + dosis:", e, "+", e, "+ ln_p1997"), b = paste("dosis + dosis:", e, "+", e, "+ ln_p1997", MOD),
                c = paste("dosis:", e, "+", e, MOD))
  as.formula(paste("dhaz ~", rhs, "+", paste(if (esp == "c") Xh else xs, collapse = " + "), extra, "|", if (esp == "c") "commid97" else "prov"))
}
fila <- function(m, nombre, term, d) tibble(modelo = nombre, termino = term, coef = coef(m)[[term]], ee = se(m)[[term]],
                                            p = pvalue(m)[[term]], n = nobs(m), comunidades = n_distinct(d$commid97[obs(m)]))

# [IA] (a), (b), (c): interacción dosis × E1 (y dosis × comprador neto, como
# robustez) | verificado: n = niños con E1; (c) no estima la dosis principal
de <- filter(b, !is.na(e1c)); dc <- filter(b, !is.na(cn))
ma <- feols(fm("e1c", "a"), de, cluster = ~commid97); mb <- feols(fm("e1c", "b"), de, cluster = ~commid97)
mc <- feols(fm("e1c", "c"), de, cluster = ~commid97)
stopifnot(!"dosis" %in% names(coef(mc)))
it <- bind_rows(fila(ma, "(a) columna (4) + dosis × E1", "dosis:e1c", de), fila(mb, "(b) (a) + dosis × pobre, urbano, ln gasto", "dosis:e1c", de),
                fila(mc, "(c) (b) con EF de comunidad [prueba principal]", "dosis:e1c", de),
                fila(ma, "(a) dosis en E1 media", "dosis", de), fila(mb, "(b) dosis en E1 media (moderadores en 0)", "dosis", de),
                fila(feols(fm("cn", "a"), dc, cluster = ~commid97), "comprador neto: (a)", "dosis:cn", dc),
                fila(feols(fm("cn", "b"), dc, cluster = ~commid97), "comprador neto: (b)", "dosis:cn", dc),
                fila(feols(fm("cn", "c"), dc, cluster = ~commid97), "comprador neto: (c)", "dosis:cn", dc))

# [IA] S7: placebo de la interacción en la cohorte de 1993 (sin los 684), E1 de
# 1993 centrada en su media; robustez de (c) con HAZ de 1997 y sin |ΔHAZ| > 3 |
# verificado: MDE = 2,80 × EE (como en D6.1)
pl <- readRDS("02_Bases/base_placebo.rds") |> filter(!en_principal) |> left_join(readRDS("02_Bases/exposicion_placebo.rds") |> select(-hhid93), by = "pidlink")
pl <- pl |> mutate(e1c = (E1_93 - mean(E1_93, na.rm = TRUE)) / 0.10, pobre = as.numeric(pobre93), urbano = as.numeric(urbano93), ln_gpc = ln_gpc93) |>
  filter(!is.na(e1c), !is.na(pobre), !is.na(urbano), !is.na(ln_gpc))
pb <- feols(as.formula(paste("dhaz ~ dosis + dosis:e1c + e1c + ln_p1997", MOD, "+ pobre + urbano + ln_gpc + edad_m93 + mujer | prov")), pl, cluster = ~commid97)
pc <- feols(as.formula(paste("dhaz ~ dosis:e1c + e1c", MOD, "+ pobre + urbano + ln_gpc + edad_m93 + mujer | commid97")), pl, cluster = ~commid97)
it <- bind_rows(it, fila(pb, "placebo 1993→1997: análogo de (b)", "dosis:e1c", pl), fila(pc, "placebo 1993→1997: análogo de (c)", "dosis:e1c", pl),
                fila(feols(fm("e1c", "c", extra = "+ haz97"), de, cluster = ~commid97), "(c) + HAZ de 1997 (acotamiento)", "dosis:e1c", de),
                fila(feols(fm("e1c", "c"), filter(de, !dhaz_mayor_3), cluster = ~commid97), "(c) sin |ΔHAZ| > 3", "dosis:e1c", filter(de, !dhaz_mayor_3))) |>
  mutate(mde_80 = 2.80 * ee)
ver(it, "Interacción dosis × E1 (por +100 % de alza y +10 pp de E1) y comprador neto")
tabla(it, "fase7_interaccion")
cat(sprintf("PRUEBA PRINCIPAL (c): dosis × E1 = %.3f (EE %.3f, p = %.3f), n = %d | placebo (c): %.3f (EE %.3f, p = %.3f), MDE 80 %% = %.3f\n",
            coef(mc)[["dosis:e1c"]], se(mc)[["dosis:e1c"]], pvalue(mc)[["dosis:e1c"]], nobs(mc),
            coef(pc)[["dosis:e1c"]], se(pc)[["dosis:e1c"]], pvalue(pc)[["dosis:e1c"]], 2.8 * se(pc)[["dosis:e1c"]]))

# [IA] Efecto de la dosis (columna 4) por grupo: E1 = 0, terciles de E1 > 0,
# comprador neto sí/no | verificado: los grupos suman los niños con E1
F4 <- as.formula(paste("dhaz ~ dosis + ln_p1997 +", paste(X, collapse = " + "), "| prov"))
de <- de |> mutate(grupo = ifelse(E1 == 0, "E1 = 0", NA))
de$grupo[de$E1 > 0] <- paste("E1 > 0, tercil", ntile(de$E1[de$E1 > 0], 3))
gr <- bind_rows(lapply(sort(unique(de$grupo)), function(g) { d <- filter(de, grupo == g)
  fila(feols(F4, d, cluster = ~commid97), g, "dosis", d) |> mutate(E1_media = mean(d$E1), E1_min = min(d$E1), E1_max = max(d$E1)) }),
  lapply(c(TRUE, FALSE), function(v) { d <- filter(dc, comprador_neto_mod == v)
  fila(feols(F4, d, cluster = ~commid97), paste("comprador neto:", ifelse(v, "sí", "no")), "dosis", d) |> mutate(E1_media = mean(d$E1, na.rm = TRUE)) }))
ver(gr, "Efecto de +100 % de alza (columna 4) por grupo de exposición"); tabla(gr, "fase7_grupos")

# [IA] Magnitud en el p25 y el p75 de E1. (b): efecto de +100 % con los demás
# moderadores en su media (EE por la vcov). (c): brecha p75 − p25 identificada
# dentro de comunidad; nivel = (b) en la media de E1 + gradiente de (c) (solo
# punto). cm = × DE OMS media de la fase 2 | verificado: contraste con vcov
DE_CM <- read.csv("04_Resultados/Tablas/fase2_escalera.csv") |> filter(modelo == "magnitud_DE_ref_OMS_cm_2000_media") |> pull(beta)
qq <- unname(quantile(de$E1, c(.25, .75))); e <- (qq - M_E1) / 0.10
mp <- c(pobre = mean(de$pobre), urbano = mean(de$urbano), ln_gpc = mean(de$ln_gpc))
lin <- function(m, w) { stopifnot(all(names(w) %in% names(coef(m))))
  v <- setNames(rep(0, length(coef(m))), names(coef(m))); v[names(w)] <- w
  c(est = sum(v * coef(m)), ee = sqrt(drop(t(v) %*% vcov(m) %*% v))) }
nivel_b <- function(ek) lin(mb, c(dosis = 1, "dosis:e1c" = ek, "dosis:pobre" = mp[["pobre"]], "dosis:urbano" = mp[["urbano"]], "dosis:ln_gpc" = mp[["ln_gpc"]]))
r <- rbind(b_p25 = nivel_b(e[1]), b_p75 = nivel_b(e[2]), b_brecha = lin(mb, c("dosis:e1c" = e[2] - e[1])),
           c_brecha = lin(mc, c("dosis:e1c" = e[2] - e[1])),
           c_p25_nivel = c(nivel_b(0)[["est"]] + coef(mc)[["dosis:e1c"]] * e[1], NA), c_p75_nivel = c(nivel_b(0)[["est"]] + coef(mc)[["dosis:e1c"]] * e[2], NA))
mag <- tibble(medida = rownames(r), HAZ = r[, "est"], ee = r[, "ee"], cm = r[, "est"] * DE_CM,
              nota = c("(b), E1 en p25, otros moderadores en su media", "(b), E1 en p75", "(b), p75 − p25",
                       "(c), p75 − p25, dentro de comunidad", "nivel de (b) en E1 media + gradiente de (c); sin EE", "ídem, p75"))
cat(sprintf("\nE1: p25 = %.3f, p75 = %.3f (en unidades de e1c: %.2f y %.2f); DE OMS media = %.3f cm\n", qq[1], qq[2], e[1], e[2], DE_CM))
ver(mag, "Efecto de +100 % de alza según la exposición del hogar"); tabla(mag, "fase7_magnitud")

# [IA] Balance (S7): ¿E1 predice el HAZ de 1997 dentro de la comunidad?, y
# ¿lo predice dosis × E1? | verificado: n
bl <- bind_rows(fila(feols(haz97 ~ e1c | commid97, de, cluster = ~commid97), "HAZ 1997 sobre E1, EF de comunidad", "e1c", de),
                fila(feols(as.formula(paste("haz97 ~ e1c + pobre + urbano + ln_gpc | commid97")), de, cluster = ~commid97),
                     "HAZ 1997 sobre E1 + pobre, urbano, ln gasto, EF de comunidad", "e1c", de),
                fila(feols(as.formula(paste("haz97 ~ dosis:e1c + e1c", MOD, "+ pobre + urbano + ln_gpc | commid97")), de, cluster = ~commid97),
                     "HAZ 1997 sobre dosis × E1 (análogo de (c))", "dosis:e1c", de))
ver(bl, "Balance de la exposición (HAZ inicial)"); tabla(bl, "fase7_balance")
