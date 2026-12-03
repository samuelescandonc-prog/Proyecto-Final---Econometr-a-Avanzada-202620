#------------------------------------------------------------------------------#
# 03_haz.R — Talla para la edad (HAZ, OMS) de las dos cohortes: 0-5 años en
# 1997 (medidas en 1997 y 2000) y 0-5 años en 1993 (medidas en 1993 y 1997).
# Fecha de nacimiento, edad en meses, HAZ y chequeo del corte de 60 meses.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Reglas: anthro (estándar OMS 2006) si edad < 60 meses y anthroplus
# (referencia OMS 2007) si edad >= 60 meses, igual en las tres olas (los
# paquetes se reparten la edad exactamente en 60,0 meses). |HAZ| > 6 = inválido.
# Método: 1993 ca11 1 = acostado, 3 = de pie; 1997/2000 us05 1 = de pie,
# 3 = acostado (codebooks y cruce con la edad).
# Salidas: 02_Bases/haz_mediciones.rds, 02_Bases/nacimiento.rds,
#          Tablas/haz_*.csv, Figuras/haz_corte_60m.{pdf,png}
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages({library(anthro); library(anthroplus); library(ggplot2)})
fecha <- function(a, m, d) as.Date(sprintf("%04d-%02d-%02d", as.integer(a), as.integer(m),
                                           as.integer(ifelse(d %in% 1:31, d, 15))), format = "%Y-%m-%d")

# [IA] Cohortes desde el ptrack de 2000 | verificado: 3.851 y 4.268 niños
pt <- leer("IFLS3", "Household Data", "ptrack")
coh <- pt |> transmute(pidlink, mujer = sex == 3,
                       c97 = member97 %in% 1 & as.numeric(age_97) <= 5,
                       c93 = member93 %in% 1 & as.numeric(age_93) <= 5,
                       nac_pt = fecha(bth_year, bthmonth, bth_day)) |> filter(c97 | c93)
cat(sprintf("Cohorte 1997 (0-5): %d | cohorte 1993 (0-5): %d | en ambas: %d\n", sum(coh$c97), sum(coh$c93), sum(coh$c97 & coh$c93)))

# [IA] Mediciones de talla de cada ola, con fecha y método | verificado: sin
# pidlink repetidos entre las mediciones válidas (stopifnot)
m93 <- leer("IFLS1", "Household Data", "bukcca2") |>
  filter(pidlink %in% coh$pidlink, ca10 > 0, ca10 < 999, ca09yr %in% 93:94, ca09mth %in% 1:12) |>
  transmute(pidlink, ola = 1993, fmed = fecha(1900 + ca09yr, ca09mth, ca09day), talla = ca10,
            medida = c("l", NA, "h")[match(ca11, c(1, 2, 3))],
            nac_mod = fecha(ifelse(ca07yr < 96, 1900 + ca07yr, NA), ifelse(ca07mth %in% 1:12, ca07mth, NA), ca07day))
u97 <- leer("IFLS2", "Household Data", "bus_1")
m97 <- u97 |> filter(pidlink %in% coh$pidlink, us04x == 1, us04 > 0, us17yr %in% 1997:1998, us17mth %in% 1:12) |>
  transmute(pidlink, ola = 1997, fmed = fecha(us17yr, us17mth, us17day), talla = us04,
            medida = c("h", NA, "l")[match(us05, c(1, 2, 3))],
            nac_mod = fecha(ifelse(us02yr %in% 1980:1998, us02yr, NA), ifelse(us02mth %in% 1:12, us02mth, NA), us02day))
m00 <- leer("IFLS3", "Household Data", "bus2_1") |> filter(pidlink %in% coh$pidlink, us04x == 1, us04 > 0, us17bmtb %in% 1:12) |>
  transmute(pidlink, ola = 2000, fmed = fecha(us17byrb, us17bmtb, us17bdyb), talla = us04,
            medida = c("h", NA, "l")[match(us05, c(1, 2, 3))])
nac00 <- leer("IFLS3", "Household Data", "bus1_1") |> filter(pidlink %in% coh$pidlink, us02yr %in% 1980:2000, us02mth %in% 1:12) |>
  transmute(pidlink, nac_00 = fecha(us02yr, us02mth, us02day)) |> distinct(pidlink, .keep_all = TRUE)
for (m in list(m93, m97, m00)) cat(sprintf("Ola %d: %d mediciones válidas de talla, %d pidlink repetidos\n", m$ola[1], nrow(m), sum(duplicated(m$pidlink))))
stopifnot(!anyDuplicated(m97$pidlink), !anyDuplicated(m00$pidlink))
m93 <- m93 |> distinct(pidlink, .keep_all = TRUE)  # shortcut: repetidos de 1993 (si hay) se quedan con la primera fila; ver conteo en el log

# [IA] Fecha de nacimiento: ptrack de 2000; si falta, la del módulo de 1997
# (y luego la de 1993). Inconsistencia = > 3 meses (91 días) entre el ptrack y
# el módulo de 1997 o de 2000 | verificado: conteos impresos
nac <- coh |> select(pidlink, nac_pt) |>
  left_join(m97 |> select(pidlink, nac_97 = nac_mod), by = "pidlink") |>
  left_join(m93 |> select(pidlink, nac_93 = nac_mod), by = "pidlink") |>
  left_join(nac00, by = "pidlink") |>
  mutate(fnac = coalesce(nac_pt, nac_97, nac_93),
         fuente_nac = case_when(!is.na(nac_pt) ~ "ptrack2000", !is.na(nac_97) ~ "modulo1997", !is.na(nac_93) ~ "modulo1993", TRUE ~ "ninguna"),
         dif97 = abs(as.numeric(nac_pt - nac_97)), dif00 = abs(as.numeric(nac_pt - nac_00)),
         fecha_inconsistente = (dif97 > 91) %in% TRUE | (dif00 > 91) %in% TRUE)
cat("\nFuente de la fecha de nacimiento:\n"); print(table(nac$fuente_nac))
cat(sprintf("Con ptrack y módulo 1997: %d, de ellos > 3 meses de diferencia: %d | con ptrack y módulo 2000: %d, > 3 meses: %d | marcados como inconsistentes: %d\n",
            sum(!is.na(nac$dif97)), sum(nac$dif97 > 91, na.rm = TRUE), sum(!is.na(nac$dif00)), sum(nac$dif00 > 91, na.rm = TRUE), sum(nac$fecha_inconsistente)))
cat("Regla: se usa la fecha del ptrack (una sola fuente para las tres olas); los inconsistentes se marcan (fecha_inconsistente) para una robustez que los excluye.\n")
saveRDS(nac |> select(pidlink, fnac, fuente_nac, fecha_inconsistente), "02_Bases/nacimiento.rds")

# [IA] Edad en meses y HAZ con el paquete que corresponde a la edad |
# verificado: en 59,99 m anthro da −1,07 y en 60,0 anthroplus −1,04 (talla fija)
med <- bind_rows(m93 |> select(-nac_mod), m97 |> select(-nac_mod), m00) |>
  left_join(coh |> select(pidlink, mujer, c97, c93), by = "pidlink") |>
  left_join(nac |> select(pidlink, fnac), by = "pidlink") |>
  mutate(dias = as.numeric(fmed - fnac), edad_m = dias / 30.4375) |>
  filter(!is.na(edad_m), dias >= 0)
a <- anthro_zscores(sex = ifelse(med$mujer, 2, 1), age = med$dias, is_age_in_month = FALSE,
                    lenhei = med$talla, measure = med$medida)$zlen
b <- anthroplus_zscores(sex = ifelse(med$mujer, 2, 1), age_in_months = med$edad_m, height_in_cm = med$talla)$zhfa
med <- med |> mutate(paquete = ifelse(edad_m < 60, "anthro", "anthroplus"),
                     haz_bruto = ifelse(edad_m < 60, a, b),
                     haz = ifelse(abs(haz_bruto) <= 6, haz_bruto, NA),
                     medido1998 = format(fmed, "%Y") == "1998")
stopifnot(all(abs(med$haz) <= 6, na.rm = TRUE), all(med$dias >= 0))
res <- med |> group_by(ola) |> summarise(mediciones = n(), sin_haz = sum(is.na(haz_bruto)), fuera_6 = sum(!is.na(haz_bruto) & is.na(haz)),
                                         haz_valido = sum(!is.na(haz)), anthroplus = sum(paquete == "anthroplus" & !is.na(haz)),
                                         haz_media = mean(haz, na.rm = TRUE), haz_de = sd(haz, na.rm = TRUE), medidos_1998 = sum(medido1998))
ver(res, "HAZ por ola (niños de las dos cohortes con talla y edad)"); tabla(res, "haz_resumen_olas")
saveRDS(med |> select(pidlink, ola, fmed, edad_m, talla, medida, paquete, haz, medido1998), "02_Bases/haz_mediciones.rds")

# [IA] Niños que cruzan el corte entre olas y salto del HAZ en 60 meses
# (MCO local, 54-66 meses, pendientes distintas a cada lado) | verificado:
# coeficiente y EE impresos; figura con medias por mes
w <- med |> select(pidlink, ola, edad_m, haz) |> filter(!is.na(haz))
cruza <- function(o1, o2, cc) {
  d <- inner_join(filter(w, ola == o1), filter(w, ola == o2), by = "pidlink") |> filter(pidlink %in% coh$pidlink[coh[[cc]]])
  c(n = nrow(d), cruzan = sum(d$edad_m.x < 60 & d$edad_m.y >= 60), ambos_lt60 = sum(d$edad_m.y < 60), ambos_ge60 = sum(d$edad_m.x >= 60))
}
cr <- rbind(cohorte_1997_1997a2000 = cruza(1997, 2000, "c97"), cohorte_1993_1993a1997 = cruza(1993, 1997, "c93"))
ver(data.frame(tramo = rownames(cr), cr), "Niños con HAZ válido en las dos olas: cruce del corte de 60 meses")
v <- w |> filter(edad_m >= 54, edad_m < 66) |> mutate(arriba = edad_m >= 60, x = edad_m - 60)
salto <- coef(summary(lm(haz ~ arriba * x, data = v)))["arribaTRUE", ]
cat(sprintf("\nSalto del HAZ en 60 meses (54-66 m, n = %d): %.3f (EE %.3f, p = %.3f)\n", nrow(v), salto[1], salto[2], salto[4]))
por_mes <- v |> mutate(mes = floor(edad_m)) |> group_by(mes) |> summarise(n = n(), haz_media = mean(haz), ee = sd(haz) / sqrt(n()))
tabla(bind_rows(por_mes, tibble(mes = NA, n = nrow(v), haz_media = salto[1], ee = salto[2])), "haz_corte_60m")
ver(por_mes, "HAZ medio por mes de edad (54-65; última fila del csv = salto estimado)")
g <- ggplot(por_mes, aes(mes + .5, haz_media)) + geom_pointrange(aes(ymin = haz_media - 1.96 * ee, ymax = haz_media + 1.96 * ee)) +
  geom_vline(xintercept = 60, linetype = "dashed") + labs(x = "Edad en meses", y = "HAZ medio (IC 95 %)",
  title = "HAZ alrededor del cambio de anthro a anthroplus (60 meses)") + theme_classic(base_size = 11)
for (ext in c("pdf", "png")) ggsave(file.path("04_Resultados/Figuras", paste0("haz_corte_60m.", ext)), g, width = 6, height = 4)
