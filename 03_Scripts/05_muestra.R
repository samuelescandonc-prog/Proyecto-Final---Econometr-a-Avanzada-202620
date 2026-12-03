#------------------------------------------------------------------------------#
# 05_muestra.R — Muestra principal (0-5 años en 1997, seguidos a 2000), cohorte
# placebo (0-5 años en 1993, seguidos a 1997), base de desgaste, flujo de la
# muestra, % imputado de controles y descriptivas de la dosis y del ΔHAZ.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Salidas: 02_Bases/base_principal.rds, base_placebo.rds, base_desgaste.rds;
#          Tablas/flujo_muestra.csv, flujo_placebo.csv, controles_imputados.csv,
#          descriptivas_dosis_dhaz.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
x    <- readRDS("02_Bases/x_1997.rds")
pre  <- readRDS("02_Bases/precios_comunidad.rds")
med  <- readRDS("02_Bases/haz_mediciones.rds")
nac  <- readRDS("02_Bases/nacimiento.rds")

# [IA] Comunidades con algún hogar entrevistado en 1998 (libro K) | verificado: 96
cv <- leer("IFLS2", "Household Data/hh97bk", "bk_cov") |> filter(ivwyr1 %in% 1998) |> select(hhid97)
ht <- leer("IFLS3", "Household Data", "htrack")
com_hog98 <- unique(ht$commid97[ht$hhid97 %in% cv$hhid97 & ht$commid97 != ""])
cat(sprintf("Comunidades con algún hogar entrevistado en 1998: %d\n", length(com_hog98)))

# [IA] Mediciones por ola en formato ancho | verificado: un renglón por niño
ola <- function(o, sufijo) med |> filter(ola == o) |> select(pidlink, edad_m, haz, medido1998) |>
  rename_with(~ paste0(.x, sufijo), -pidlink)
d <- x |> left_join(ola(1997, "97"), by = "pidlink") |> left_join(ola(2000, "00"), by = "pidlink") |>
  left_join(nac, by = "pidlink") |>
  left_join(pre |> select(commid, dosis, dosis_cruda, dosis_kg, dosis_kg_cruda, starts_with("dosis_"), starts_with("p1997"), starts_with("nrep_"), ln_p1997, precio98, precio98_lib2),
            by = c("commid97" = "commid"))

# [IA] Flujo de la muestra: cada paso exige los anteriores | verificado:
# perdidos = diferencia entre pasos consecutivos
pasos <- list(
  "1. Miembro del hogar en 1997, 0-5 años" = rep(TRUE, nrow(d)),
  "2. Hogar en una comunidad IFLS en 1997" = !is.na(d$commid97),
  "3. Comunidad con precio en 1997 y 2000 (dosis)" = !is.na(d$dosis),
  "4. Talla y edad en 1997" = !is.na(d$edad_m97),
  "5. HAZ válido en 1997 (|HAZ| <= 6)" = !is.na(d$haz97),
  "6. Talla y edad en 2000" = !is.na(d$edad_m00),
  "7. HAZ válido en 2000 (muestra principal)" = !is.na(d$haz00))
motivo <- c("—", "hogar fuera de las comunidades IFLS (sin precio comunitario)", "comunidad sin precio válido en algún año",
            "sin evaluación de talla en 1997 o sin fecha de nacimiento", "HAZ fuera de ±6 en 1997",
            "no medido en 2000 (salió del hogar, murió o no se midió)", "HAZ fuera de ±6 en 2000")
acum <- Reduce(`&`, pasos, accumulate = TRUE)
flujo <- tibble(paso = names(pasos), ninos = sapply(acum, sum),
                comunidades = sapply(acum, function(k) n_distinct(d$commid97[k & !is.na(d$commid97)])),
                motivo_perdida = motivo) |> mutate(perdidos = lag(ninos) - ninos, .after = comunidades)
ver(flujo, "Flujo de la muestra principal"); tabla(flujo, "flujo_muestra")
for (i in seq_along(acum)) d[[sprintf("paso%d", i)]] <- acum[[i]]
saveRDS(d, "02_Bases/base_desgaste.rds")

# [IA] Muestra principal, ΔHAZ y controles imputados (NA -> base + indicador
# falta_); los moderadores conservan su versión con NA (sufijo _mod) |
# verificado: % imputado por control impreso y > 20 % marcado
b <- d |> filter(paso7) |> mutate(dhaz = haz00 - haz97, dhaz_mayor_3 = abs(dhaz) > 3,
                                  prov = substr(commid97, 1, 2), hog98 = commid97 %in% com_hog98)
for (v in c("pobre", "urbano", "madre_mas_primaria", "comprador_neto")) b[[paste0(v, "_mod")]] <- b[[v]]
controles <- c("edad_m97", "mujer", "tam_hogar", "urbano", "madre_mas_primaria", "ln_gpc", "pobre",
               "comprador_neto", "productor_arroz", "electricidad", "agua_tuberia",
               "via_asfalto", "electricidad_com", "agua_tuberia_com")
imp <- tibble(control = controles, pct_imputado = sapply(controles, function(v) 100 * mean(is.na(b[[v]])))) |>
  mutate(supera_20pct = pct_imputado > 20)
for (v in controles) {
  falta <- is.na(b[[v]])
  if (any(falta)) {
    b[[paste0("falta_", v)]] <- falta
    b[[v]][falta] <- if (is.logical(b[[v]])) FALSE else median(b[[v]], na.rm = TRUE)
  }
}
ver(imp, "Controles de 1997: % imputado en la muestra principal"); tabla(imp, "controles_imputados")
stopifnot(!anyDuplicated(b$pidlink), all(abs(b$dhaz) <= 12), !anyNA(b[controles]))
saveRDS(b, "02_Bases/base_principal.rds")

# [IA] Marcas de anticipación en la muestra principal | verificado: conteos
cat(sprintf("\nAnticipación (muestra principal): niños medidos en 1998 = %d; en comunidades con precio de 1997 levantado en 1998 = %d niños / %d comunidades (libro 2: %d / %d); comunidades con algún hogar en 1998 = %d niños / %d comunidades\n",
            sum(b$medido199897), sum(b$precio98), n_distinct(b$commid97[b$precio98]),
            sum(b$precio98_lib2), n_distinct(b$commid97[b$precio98_lib2]), sum(b$hog98), n_distinct(b$commid97[b$hog98])))
cat(sprintf("Prueba principal de anticipación (sin las comunidades con precio de 1998 ni los niños medidos en 1998): %d niños, %d comunidades\n",
            sum(!b$precio98 & !b$medido199897), n_distinct(b$commid97[!b$precio98 & !b$medido199897])))
cat(sprintf("Fechas de nacimiento inconsistentes (> 3 meses) en la muestra principal: %d | |ΔHAZ| > 3: %d (%.1f %%)\n",
            sum(b$fecha_inconsistente), sum(b$dhaz_mayor_3), 100 * mean(b$dhaz_mayor_3)))

# [IA] Descriptivas de la dosis (comunidad y niño) y del ΔHAZ, y cola del ΔHAZ
# por tercil de la dosis | verificado: comparables con 02_precios.R
com <- distinct(b, commid97, .keep_all = TRUE)
desc <- tibble(
  variable = c("dosis (comunidades de la muestra)", "dosis (niños)", "dhaz", "haz97", "haz00"),
  n = c(nrow(com), nrow(b), nrow(b), nrow(b), nrow(b)),
  media = c(mean(com$dosis), mean(b$dosis), mean(b$dhaz), mean(b$haz97), mean(b$haz00)),
  de = c(sd(com$dosis), sd(b$dosis), sd(b$dhaz), sd(b$haz97), sd(b$haz00)),
  p10 = c(quantile(com$dosis, .1), quantile(b$dosis, .1), quantile(b$dhaz, .1), quantile(b$haz97, .1), quantile(b$haz00, .1)),
  mediana = c(median(com$dosis), median(b$dosis), median(b$dhaz), median(b$haz97), median(b$haz00)),
  p90 = c(quantile(com$dosis, .9), quantile(b$dosis, .9), quantile(b$dhaz, .9), quantile(b$haz97, .9), quantile(b$haz00, .9)))
ver(desc, "Descriptivas de la muestra principal"); tabla(desc, "descriptivas_dosis_dhaz")
cola <- b |> mutate(tercil_dosis = ntile(dosis, 3)) |> group_by(tercil_dosis) |>
  summarise(ninos = n(), dosis_media = mean(dosis), dhaz_media = mean(dhaz), pct_dhaz_mayor_3 = 100 * mean(dhaz_mayor_3))
ver(cola, "ΔHAZ por tercil de la dosis (niños; descriptivo, sin controles)"); tabla(cola, "dhaz_por_tercil_dosis")

# [IA] Cohorte placebo (0-5 en 1993, HAZ válido en 1993 y 1997), con la dosis
# de su comunidad de 1997 (principal) y de 1993 (alternativa) | verificado: flujo impreso
pt <- leer("IFLS3", "Household Data", "ptrack") |> filter(member93 %in% 1, as.numeric(age_93) <= 5) |>
  transmute(pidlink, hhid93, hhid97, mujer = sex == 3)
c93 <- leer("IFLS1", "Household Data", "bukksc1") |> distinct(hhid93, commid93)
c97 <- ht |> filter(commid97 != "") |> distinct(hhid97, commid97)
p <- pt |> left_join(c93, by = "hhid93") |> left_join(c97, by = "hhid97") |>
  left_join(ola(1993, "93"), by = "pidlink") |> left_join(ola(1997, "97"), by = "pidlink") |>
  left_join(nac, by = "pidlink") |>
  left_join(pre |> select(commid, dosis, ln_p1997), by = c("commid97" = "commid")) |>
  left_join(pre |> select(commid, dosis_c93 = dosis), by = c("commid93" = "commid"))
pasos_p <- list("1. Miembro del hogar en 1993, 0-5 años" = rep(TRUE, nrow(p)),
                "2. HAZ válido en 1993" = !is.na(p$haz93),
                "3. HAZ válido en 1997" = !is.na(p$haz97),
                "4. Comunidad IFLS en 1997 con dosis" = !is.na(p$dosis))
acum_p <- Reduce(`&`, pasos_p, accumulate = TRUE)
flujo_p <- tibble(paso = names(pasos_p), ninos = sapply(acum_p, sum),
                  comunidades_1997 = sapply(acum_p, function(k) n_distinct(p$commid97[k & !is.na(p$commid97)]))) |>
  mutate(perdidos = lag(ninos) - ninos)
ver(flujo_p, "Flujo de la cohorte placebo"); tabla(flujo_p, "flujo_placebo")
pl <- p |> filter(acum_p[[4]]) |> mutate(dhaz = haz97 - haz93, prov = substr(commid97, 1, 2),
                                         en_principal = pidlink %in% b$pidlink)
cat(sprintf("Placebo: %d niños en %d comunidades de 1997; con dosis de su comunidad de 1993: %d; misma comunidad en 1993 y 1997: %d; también en la muestra principal: %d\n",
            nrow(pl), n_distinct(pl$commid97), sum(!is.na(pl$dosis_c93)), sum(pl$commid93 == pl$commid97, na.rm = TRUE), sum(pl$en_principal)))
cat(sprintf("ΔHAZ 1993→1997 en la placebo: media %.3f (DE %.3f)\n", mean(pl$dhaz), sd(pl$dhaz)))
stopifnot(!anyDuplicated(pl$pidlink))
saveRDS(pl, "02_Bases/base_placebo.rds")
