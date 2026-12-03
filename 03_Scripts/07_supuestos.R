#------------------------------------------------------------------------------#
# 07_supuestos.R — Fase 3: comprobaciones de los supuestos de identificación.
# Triple diferencia y placebo (S1), sensibilidad de Rambachan y Roth (S1),
# balance (S3), desgaste (S5), anticipación (S2), linealidad (S6), choques
# simultáneos (S3) y derrames (S4).
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Salidas: Tablas/fase3_*.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(fixest))
setFixest_notes(FALSE)
b  <- readRDS("02_Bases/base_principal.rds")
pl <- readRDS("02_Bases/base_placebo.rds")
dg <- readRDS("02_Bases/base_desgaste.rds")
X <- c("edad_m97", "mujer", "tam_hogar", "urbano", "madre_mas_primaria", "ln_gpc", "pobre", "comprador_neto",
       "productor_arroz", "electricidad", "agua_tuberia", "via_asfalto", "electricidad_com", "agua_tuberia_com",
       grep("^falta_", names(b), value = TRUE))
xs <- paste(X, collapse = " + ")
F4 <- function(extra = "", fe = "prov") as.formula(paste("dhaz ~ dosis + ln_p1997 +", xs, extra, "|", fe))
fila <- function(m, nombre, coef = "dosis", d = NULL) {
  ct <- coeftable(m)[coef, , drop = FALSE]
  tibble(prueba = nombre, termino = coef, coef = ct[, 1], ee = ct[, 2], p = ct[, 4], n = nobs(m),
         comunidades = if (is.null(d)) NA_integer_ else n_distinct(d$commid97))
}
m4 <- feols(F4(), b, cluster = ~commid97)
cat(sprintf("Referencia, columna (4): β = %.3f (EE %.3f), n = %d\n", coef(m4)["dosis"], se(m4)["dosis"], nobs(m4)))

# [IA] 1. Triple diferencia: apila el cambio «post» (1997→2000, muestra
# principal) y el «pre» (1993→1997, placebo sin los 684 que están en las dos
# cohortes; D1.15), con la dosis de la comunidad de 1997, controles
# comparables (edad al inicio y sexo) por periodo y EF de provincia × periodo |
# verificado: β_post − β_pre con su EE por la vcov conjunta
apilar <- function(pre_d, dosis_pre = "dosis") bind_rows(
  b |> transmute(pidlink, commid97, prov, periodo = "post", dhaz, dosis, ln_p1997, edad_base = edad_m97, mujer),
  pre_d |> transmute(pidlink, commid97, prov, periodo = "pre", dhaz, dosis = .data[[dosis_pre]], ln_p1997, edad_base = edad_m93, mujer)) |>
  filter(!is.na(dosis)) |>
  mutate(post = periodo == "post", d_post = dosis * post, d_pre = dosis * !post)
triple <- function(st, nombre) {
  m <- feols(dhaz ~ d_pre + d_post + i(periodo, ln_p1997) + i(periodo, edad_base) + i(periodo, mujer) | prov^periodo, st, cluster = ~commid97)
  V <- vcov(m)[c("d_pre", "d_post"), c("d_pre", "d_post")]; bb <- coef(m)[c("d_pre", "d_post")]
  dif <- bb[[2]] - bb[[1]]; ee_dif <- sqrt(V[1, 1] + V[2, 2] - 2 * V[1, 2])
  out <- tibble(variante = nombre, beta_pre = bb[[1]], ee_pre = sqrt(V[1, 1]), p_pre = pvalue(m)[["d_pre"]],
                beta_post = bb[[2]], ee_post = sqrt(V[2, 2]), p_post = pvalue(m)[["d_post"]],
                triple_dif = dif, ee_triple = ee_dif, p_triple = 2 * pt(-abs(dif / ee_dif), n_distinct(st$commid97) - 1),
                n_pre = sum(!st$post), n_post = sum(st$post), comunidades = n_distinct(st$commid97))
  list(tab = out, m = m, V = V, bb = bb)
}
t_main <- triple(apilar(filter(pl, !en_principal)), "principal: placebo sin los niños de las dos cohortes")
t_rob1 <- triple(apilar(pl), "robustez: placebo con los 684 niños de las dos cohortes")
t_rob2 <- triple(apilar(filter(pl, !en_principal), "dosis_c93"), "robustez: placebo con la dosis de su comunidad de 1993")
mp <- feols(as.formula(paste("dhaz ~ dosis + ln_p1997 + edad_m93 + mujer | prov")), filter(pl, !en_principal), cluster = ~commid97)
tt <- bind_rows(t_main$tab, t_rob1$tab, t_rob2$tab)
ver(tt, "Placebo, β_post y triple diferencia (dosis por +100 %)")
cat(sprintf("Placebo solo (1993→1997, edad, sexo, ln P1997 y EF de provincia): β = %.3f (EE %.3f, p = %.3f), n = %d\n",
            coef(mp)["dosis"], se(mp)["dosis"], pvalue(mp)["dosis"], nobs(mp)))
tabla(tt, "fase3_triple")

# [IA] 2. Rambachan y Roth (2023), magnitudes relativas: estudio de eventos con
# 1997 como referencia (b_1993 = −β_pre, b_2000 = β_post) y su vcov conjunta;
# HonestDiD con un periodo previo (IC C-LF, que incorpora la incertidumbre de
# b_1993) | verificado: corre con numPrePeriods = 1; con M̄ = 0 el IC es casi
# el de β_post
bh <- c(-t_main$bb[[1]], t_main$bb[[2]])
Vh <- t_main$V * matrix(c(1, -1, -1, 1), 2)
r <- HonestDiD::createSensitivityResults_relativeMagnitudes(betahat = bh, sigma = Vh, numPrePeriods = 1,
                                                             numPostPeriods = 1, Mbarvec = seq(0, 2, by = 0.05))
sens <- tibble(Mbar = r$Mbar, ic_inf = r$lb, ic_sup = r$ub, metodo = "HonestDiD, magnitudes relativas (C-LF)")
quiebre <- min(sens$Mbar[sens$ic_inf <= 0 & sens$ic_sup >= 0])
ver(sens |> filter(abs(Mbar * 10 - round(Mbar * 10)) < 1e-9), "Sensibilidad de Rambachan y Roth (IC 95 % de β_post por M̄)")
cat(sprintf("M̄ de quiebre (primer M̄ de la grilla de 0,05 en que el IC incluye 0): %.2f\n", quiebre))
sens$Mbar_quiebre <- quiebre
cat(sprintf("Insumos: b_1993 = %.3f (EE %.3f), b_2000 = %.3f (EE %.3f). Con M̄ = 1 se permite que la violación post sea tan grande como la tendencia previa estimada.\n",
            bh[1], sqrt(Vh[1, 1]), bh[2], sqrt(Vh[2, 2])))
tabla(sens, "fase3_honestdid")

# [IA] 3. Balance: cada característica de 1997 sobre la dosis con EF de
# provincia, agrupado por comunidad; F conjunta de todas las X sobre la dosis |
# verificado: n por regresión
bal_vars <- c(setdiff(X, grep("^falta_", X, value = TRUE)), "haz97", "sequia_incendio97", "sequia97", "incendio97", "ln_p1997")
bb2 <- b |> mutate(across(all_of(bal_vars), as.numeric))
bal <- bind_rows(lapply(bal_vars, function(v) {
  m <- feols(as.formula(paste(v, "~ dosis | prov")), bb2, cluster = ~commid97)
  fila(m, v, d = bb2) |> mutate(media = mean(bb2[[v]]), de = sd(bb2[[v]]))
}))
mj <- feols(as.formula(paste("dosis ~", paste(setdiff(bal_vars, c("ln_p1997", "sequia_incendio97")), collapse = " + "), "| prov")), bb2, cluster = ~commid97)
wj <- wald(mj, print = FALSE)
ver(bal |> select(prueba, coef, ee, p, media, de), "Balance: característica de 1997 sobre la dosis (EF de provincia)")
cat(sprintf("F conjunta (dosis sobre %d características de 1997, EF de provincia, agrupado): F = %.3f, p = %.3f\n", length(coef(mj)), wj$stat, wj$p))
tabla(bind_rows(bal, tibble(prueba = "F_conjunta", coef = wj$stat, p = wj$p, n = nobs(mj))), "fase3_balance")

# [IA] 4. Desgaste: entre los niños cuya comunidad tiene dosis, probabilidad de
# llegar a la muestra final y de pasar cada paso, sobre la dosis, sin y con EF
# de provincia | verificado: n de cada paso coincide con flujo_muestra.csv
dd <- dg |> filter(paso3) |> mutate(prov = substr(commid97, 1, 2), across(starts_with("paso"), as.numeric))
pasos <- list("en la muestra final (paso 7 | paso 3)" = c("paso7", "paso3"), "talla y edad 1997 (4 | 3)" = c("paso4", "paso3"),
              "HAZ válido 1997 (5 | 4)" = c("paso5", "paso4"), "talla y edad 2000 (6 | 5)" = c("paso6", "paso5"),
              "HAZ válido 2000 (7 | 6)" = c("paso7", "paso6"))
des <- bind_rows(lapply(names(pasos), function(k) {
  s <- dd[dd[[pasos[[k]][2]]] == 1, ]
  f0 <- paste(pasos[[k]][1], "~ dosis")
  bind_rows(fila(feols(as.formula(f0), s, cluster = ~commid97), paste(k, "| sin EF"), d = s),
            fila(feols(as.formula(paste(f0, "| prov")), s, cluster = ~commid97), paste(k, "| EF provincia"), d = s)) |>
    mutate(tasa = mean(s[[pasos[[k]][1]]]))
}))
ver(des, "Desgaste según la dosis (MCO lineal de probabilidad, por +100 %)"); tabla(des, "fase3_desgaste")

# [IA] 5. Anticipación: (4) sin las comunidades con precio de 1997 levantado en
# 1998 ni los niños medidos en 1998 (principal) y variantes | verificado: n
ant <- list("principal: sin comunidades con precio de 1998 (cualquier fuente) ni niños medidos en 1998" = with(b, !precio98 & !medido199897),
            "variante: sin comunidades con libro 2 en 1998 ni niños medidos en 1998" = with(b, !precio98_lib2 & !medido199897),
            "variante: sin comunidades con algún hogar entrevistado en 1998 ni niños medidos en 1998" = with(b, !hog98 & !medido199897),
            "solo sin los niños medidos en 1998" = !b$medido199897)
an <- bind_rows(fila(m4, "columna (4), muestra completa", d = b),
                bind_rows(lapply(names(ant), function(k) { s <- b[ant[[k]], ]; fila(feols(F4(), s, cluster = ~commid97), k, d = s) })))
ver(an, "Anticipación"); tabla(an, "fase3_anticipacion")

# [IA] 6. Linealidad: terciles de la dosis dentro de provincia (cortados entre
# comunidades), comparados con lo que implica el β lineal | verificado: dosis
# media por tercil impresa
ter <- b |> distinct(commid97, prov, dosis) |> group_by(prov) |> mutate(tercil = ntile(dosis, 3)) |> ungroup()
bl <- b |> left_join(ter |> select(commid97, tercil), by = "commid97")
ml <- feols(as.formula(paste("dhaz ~ i(tercil, ref = 1) + ln_p1997 +", xs, "| prov")), bl, cluster = ~commid97)
md <- tapply(bl$dosis, bl$tercil, mean)
lin <- bind_rows(lapply(2:3, function(k) fila(ml, paste0("tercil ", k, " frente a 1 (dentro de provincia)"), paste0("tercil::", k), d = bl) |>
                          mutate(implicado_lineal = coef(m4)[["dosis"]] * (md[[k]] - md[[1]]), dosis_media_tercil = md[[k]], dosis_media_t1 = md[[1]])))
ver(lin, "Linealidad: terciles dentro de provincia frente a lo implicado por β lineal"); tabla(lin, "fase3_linealidad")

# [IA] 7. Choques simultáneos: sequía/incendio de 1997 y EF de kabupaten |
# verificado: número de kabupaten impreso
ch <- bind_rows(fila(m4, "columna (4)", d = b),
                fila(feols(F4("+ sequia_incendio97"), b, cluster = ~commid97), "(4) + sequía o incendio en 1997", d = b),
                fila(feols(F4("+ sequia97 + incendio97"), b, cluster = ~commid97), "(4) + sequía y incendio por separado", d = b),
                fila(feols(F4(fe = "kabupaten"), b, cluster = ~commid97), "(4) con EF de kabupaten en lugar de provincia", d = b))
cat(sprintf("\nKabupaten en la muestra: %d; comunidades con sequía o incendio en 1997: %d\n", n_distinct(b$kabupaten),
            n_distinct(b$commid97[b$sequia_incendio97])))
kc <- table(tapply(b$kabupaten, b$commid97, function(x) names(which.max(table(x)))))
cat(sprintf("Con EF de kabupaten solo identifican las comunidades que comparten kabupaten: %d kabupaten con >= 2 comunidades (%d comunidades); %d comunidades están solas en su kabupaten\n",
            sum(kc >= 2), sum(kc[kc >= 2]), sum(kc == 1)))
ver(ch, "Choques simultáneos"); tabla(ch, "fase3_choques")

# [IA] 8. Derrames (SUTVA): dosis media de las otras comunidades del mismo
# kabupaten, y mudanza fuera de la comunidad de 1997 según la dosis |
# verificado: comunidades sin vecinas salen y se reporta n
ck <- b |> count(commid97, kabupaten) |> group_by(commid97) |> slice_max(n, n = 1, with_ties = FALSE) |> ungroup() |>
  left_join(distinct(b, commid97, dosis), by = "commid97") |>
  group_by(kabupaten) |> mutate(dosis_vecinas = ifelse(n() > 1, (sum(dosis) - dosis) / (n() - 1), NA)) |> ungroup()
bs <- b |> left_join(ck |> select(commid97, dosis_vecinas), by = "commid97") |> filter(!is.na(dosis_vecinas))
pt <- leer("IFLS3", "Household Data", "ptrack") |> select(pidlink, hhid00)
h0 <- leer("IFLS3", "Household Data", "htrack") |> distinct(hhid00, commid00)
bm <- b |> left_join(pt, by = "pidlink") |> left_join(h0, by = "hhid00") |> mutate(se_mudo = as.character(commid00) != commid97)
su <- bind_rows(fila(feols(F4(), bs, cluster = ~commid97), "(4) en comunidades con vecinas en el kabupaten", d = bs),
                fila(feols(F4("+ dosis_vecinas"), bs, cluster = ~commid97), "(4) + dosis media de las vecinas: dosis propia", d = bs),
                fila(feols(F4("+ dosis_vecinas"), bs, cluster = ~commid97), "(4) + dosis media de las vecinas: dosis vecinas", "dosis_vecinas", d = bs),
                fila(feols(se_mudo ~ dosis | prov, bm |> mutate(se_mudo = as.numeric(se_mudo)), cluster = ~commid97),
                     "Pr(vive en 2000 fuera de su comunidad de 1997) sobre la dosis", d = bm) |> mutate(tasa = mean(bm$se_mudo, na.rm = TRUE)))
ver(su, "Derrames y migración"); tabla(su, "fase3_sutva")
