#------------------------------------------------------------------------------#
# 11_exposicion.R — Fase 7: exposición del hogar al precio del arroz, medida
# antes del alza. E1 = participación del arroz comprado en el gasto mensual
# (1997 y, para el placebo, 1993); E2 = arroz de producción propia; E3 =
# comprador neto. Descriptivas y varianza dentro de comunidad.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Unidades (codebooks): 1997 b1_ks1 ks02/ks03 = Rp de la última semana
# (hh97b1.pdf); 1993 buk1ks1 ks02rp/ks03rp = Rp de la última semana, ítem A =
# arroz; si otro ítem se compró junto con el arroz (ks01 = "A"), su costo va en
# la fila del arroz (DRU1195.4.Book1.pdf). Reglas en decisiones.md D7.2-D7.4.
# Salidas: 02_Bases/exposicion.rds, exposicion_placebo.rds; Tablas/fase7_exposicion_*.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
b <- readRDS("02_Bases/base_principal.rds")
pl <- readRDS("02_Bases/base_placebo.rds")
x <- readRDS("02_Bases/x_1997.rds")

# [IA] 1997: arroz comprado y propio de la semana (solo respuestas válidas;
# si no, NA) y gasto mensual total del agregado D1.12 (= gpc × tamaño) |
# verificado: participaciones > 1 y gastos <= 0 se cuentan y pasan a NA
arroz <- leer("IFLS2", "Household Data/hh97b1", "b1_ks1") |> filter(ks1type == "A") |>
  transmute(hhid97, compra_sem = ifelse(ks02x %in% 1, ks02, NA), propio_sem = ifelse(ks03x %in% 1, ks03, NA))
hog <- x |> distinct(hhid97, .keep_all = TRUE) |> select(hhid97, gpc, tam_hogar) |>
  mutate(gasto_mes = gpc * tam_hogar) |> left_join(arroz, by = "hhid97") |>
  mutate(E1_bruta = compra_sem * 30 / 7 / gasto_mes, E2_bruta = propio_sem * 30 / 7 / gasto_mes,
         E1 = ifelse(gasto_mes > 0 & E1_bruta <= 1, E1_bruta, NA), E2 = ifelse(gasto_mes > 0 & E2_bruta <= 1, E2_bruta, NA))
nin <- hog |> semi_join(b, by = "hhid97")
cat(sprintf("Hogares de la muestra: %d | gasto <= 0 o faltante: %d | E1 > 1: %d | E2 > 1: %d | E1 NA final: %d | E2 NA final: %d\n",
            nrow(nin), sum(!(nin$gasto_mes > 0), na.rm = TRUE) + sum(is.na(nin$gasto_mes)), sum(nin$E1_bruta > 1, na.rm = TRUE),
            sum(nin$E2_bruta > 1, na.rm = TRUE), sum(is.na(nin$E1)), sum(is.na(nin$E2))))
p99 <- quantile(hog$E1[hog$hhid97 %in% b$hhid97], .99, na.rm = TRUE); mx <- max(hog$E1[hog$hhid97 %in% b$hhid97], na.rm = TRUE)
WINS <- mx > 2 * p99  # regla D7.2, fijada antes de mirar
cat(sprintf("E1 en la muestra: p99 = %.3f, máximo = %.3f -> winsorización en p99: %s\n", p99, mx, WINS))
if (WINS) hog$E1 <- pmin(hog$E1, p99)

# [IA] Base por niño con E1-E3 y sus correlatos | verificado: un renglón por niño
ex <- b |> select(pidlink, hhid97, commid97, prov, dosis, pobre_mod, urbano_mod, ln_gpc, productor_arroz, comprador_neto_mod, falta_ln_gpc) |>
  left_join(hog |> select(hhid97, E1, E2), by = "hhid97") |>
  mutate(ln_gpc = ifelse(falta_ln_gpc %in% TRUE, NA, ln_gpc))
stopifnot(!anyDuplicated(ex$pidlink), nrow(ex) == nrow(b))
q <- quantile(ex$E1, c(.1, .25, .5, .75, .9), na.rm = TRUE)
des <- tibble(medida = c("ninos", "ninos_con_E1", "media", "de", "p10", "p25", "mediana", "p75", "p90", "pct_E1_cero",
                         "E2_media", "pct_E2_positiva", "pct_comprador_neto"),
              valor = c(nrow(ex), sum(!is.na(ex$E1)), mean(ex$E1, na.rm = TRUE), sd(ex$E1, na.rm = TRUE), q,
                        100 * mean(ex$E1 == 0, na.rm = TRUE), mean(ex$E2, na.rm = TRUE), 100 * mean(ex$E2 > 0, na.rm = TRUE),
                        100 * mean(ex$comprador_neto_mod, na.rm = TRUE)))
ver(des, "E1: participación del arroz comprado en el gasto mensual del hogar, 1997 (niños de la muestra principal)")
co <- sapply(c(pobre = "pobre_mod", urbano = "urbano_mod", ln_gasto_pc = "ln_gpc", productor_arroz = "productor_arroz", E2 = "E2", comprador_neto = "comprador_neto_mod"),
             function(v) cor(ex$E1, as.numeric(ex[[v]]), use = "complete.obs"))
ver(tibble(variable = names(co), correlacion_con_E1 = co), "Correlación de E1 con características del hogar (niños)")

# [IA] Varianza de E1 dentro de comunidad = 1 − R² de E1 sobre EF de
# comunidad, entre los niños con E1 | verificado: entre 0 y 100
e <- filter(ex, !is.na(E1))
r2 <- summary(lm(E1 ~ factor(commid97), e))$r.squared
cat(sprintf("Varianza de E1 dentro de las comunidades: %.1f %% (entre comunidades %.1f %%; %d niños, %d comunidades)\n",
            100 * (1 - r2), 100 * r2, nrow(e), n_distinct(e$commid97)))
tabla(bind_rows(des, tibble(medida = c(paste0("cor_E1_", names(co)), "pct_varianza_dentro_comunidad"), valor = c(co, 100 * (1 - r2)))),
      "fase7_exposicion_descriptivas")
saveRDS(ex |> select(pidlink, E1, E2), "02_Bases/exposicion.rds")

# [IA] 1993 (cohorte placebo): arroz comprado (ítem A), hogares con compras
# combinadas en la fila del arroz -> NA; gasto mensual análogo a D1.12 |
# verificado: códigos 999995-999999 y 99999995+ a NA; conteos impresos
H93 <- "Household Data"
cod <- function(v) ifelse(v %in% c(999995:999999, 99999995:99999999), NA, v)
k1 <- leer("IFLS1", H93, "buk1ks1") |> mutate(ks01 = trimws(ks01), ks02rp = cod(ks02rp), ks03rp = cod(ks03rp))
comb <- unique(k1$hhid93[k1$item != "A" & k1$ks01 %in% "A"])  # el ítem combinado no trae valor propio: va en la fila del arroz
cat(sprintf("1993: filas con ks01 distinto del ítem (compras combinadas, cualquier alimento): %d\n", sum(nzchar(k1$ks01) & k1$ks01 != k1$item, na.rm = TRUE)))
s93 <- function(d, v, f = 1) d |> group_by(hhid93) |> summarise(m = f * sum(cod(.data[[v]]), na.rm = TRUE))
g93 <- k1 |> group_by(hhid93) |> summarise(alim = sum(ks02rp, na.rm = TRUE) + sum(ks03rp, na.rm = TRUE),
                                           arroz_c = sum(ks02rp[item == "A"], na.rm = TRUE)) |>
  left_join(s93(leer("IFLS1", H93, "buk1ks2b"), "ks06rp") |> rename(nal_mes = m), by = "hhid93") |>
  left_join(s93(leer("IFLS1", H93, "buk1ks3a"), "ks08rp") |> rename(nal_anio = m), by = "hhid93") |>
  left_join(leer("IFLS1", H93, "buk1ks3b") |> transmute(hhid93, educ = coalesce(cod(ks10a1), 0) + coalesce(cod(ks11a1), 0) / 12), by = "hhid93") |>
  left_join(leer("IFLS1", H93, "buk1kr1") |> transmute(hhid93, arriendo = coalesce(cod(kr04r1), cod(kr05r1), 0)), by = "hhid93") |>
  left_join(leer("IFLS1", H93, "bukkar2") |> count(hhid93, name = "tam93"), by = "hhid93") |>
  mutate(across(c(nal_mes, nal_anio, educ, arriendo), ~ coalesce(.x, 0)),
         gasto93 = alim * 30 / 7 + nal_mes + nal_anio / 12 + educ + arriendo,
         E1_93 = ifelse(hhid93 %in% comb | !(gasto93 > 0), NA, arroz_c * 30 / 7 / gasto93),
         E1_93 = ifelse(E1_93 <= 1, E1_93, NA), gpc93 = ifelse(gasto93 > 0, gasto93 / tam93, NA))
cat(sprintf("\n1993: hogares con consumo: %d | con compra de arroz combinada con otros alimentos (E1 = NA): %d | gasto pc mediano: Rp %.0f\n",
            nrow(g93), length(comb), median(g93$gpc93, na.rm = TRUE)))

# [IA] Línea de pobreza de 1993 por provincia y zona: Widyanti et al. (2009),
# Appendix 1, columna 1993, p. 18 impresa (p. 23 del PDF) | verificado: tres
# valores al azar contra el PDF si SMERU_PDF existe
l93 <- tribble(~prov, ~nombre, ~urbano, ~rural,
  12, "North Sumatra", 24849, 24071,   13, "West Sumatra", 24949, 22567,   16, "South Sumatra", 24587, 23083,
  18, "Lampung", 26746, 23578,         31, "Jakarta", 31551, NA,           32, "West Java", 32221, 28768,
  33, "Central Java", 28473, 25208,    34, "Yogyakarta", 30453, 25495,     35, "East Java", 28210, 26965,
  51, "Bali", 33601, 31291,            52, "West Nusa Tenggara", 26286, 27072, 63, "South Kalimantan", 28213, 24425,
  73, "South Sulawesi", 27560, 25951)
pdf <- Sys.getenv("SMERU_PDF")
if (nzchar(pdf) && file.exists(pdf) && requireNamespace("pdftools", quietly = TRUE)) {
  pag <- strsplit(pdftools::pdf_text(pdf)[23], "\n")[[1]]
  larga <- pivot_longer(l93, c(urbano, rural), names_to = "zona", values_to = "linea") |> filter(!is.na(linea))
  for (i in sample(nrow(larga), 3)) {
    fila <- grep(larga$nombre[i], pag, value = TRUE)[1]
    ok <- grepl(format(larga$linea[i], big.mark = ","), fila, fixed = TRUE)
    cat(sprintf("Línea 1993 %s %s = %s | en el PDF: %s | coincide: %s\n", larga$nombre[i], larga$zona[i],
                format(larga$linea[i], big.mark = ","), trimws(gsub("\\s+", " ", fila)), ok)); stopifnot(ok)
  }
} else cat("PDF de SMERU no disponible en esta corrida (SMERU_PDF).\n")
sc93 <- leer("IFLS1", H93, "bukksc1") |> distinct(hhid93, .keep_all = TRUE) |>
  transmute(hhid93, prov93 = as.numeric(sc01), urbano93 = ifelse(sc05 %in% 1:2, sc05 == 1, NA))
cat("Zona en bukksc1 (sc05, 1 = urbano, 2 = rural):\n"); print(table(sc93$urbano93, useNA = "ifany"))
g93 <- g93 |> left_join(sc93, by = "hhid93") |> left_join(l93 |> select(prov93 = prov, lu = urbano, lr = rural), by = "prov93") |>
  mutate(pobre93 = gpc93 < ifelse(urbano93, lu, lr), ln_gpc93 = log(gpc93))
ep <- pl |> filter(!en_principal) |> select(pidlink, hhid93) |> left_join(g93 |> select(hhid93, E1_93, pobre93, urbano93, ln_gpc93), by = "hhid93")
stopifnot(!anyDuplicated(ep$pidlink))
cat(sprintf("Placebo (sin los 684): %d niños | con E1 de 1993: %d | E1_93 media %.3f, mediana %.3f, %% cero %.1f | pobres 1993: %.1f %%\n",
            nrow(ep), sum(!is.na(ep$E1_93)), mean(ep$E1_93, na.rm = TRUE), median(ep$E1_93, na.rm = TRUE),
            100 * mean(ep$E1_93 == 0, na.rm = TRUE), 100 * mean(ep$pobre93, na.rm = TRUE)))
tabla(tibble(medida = c("ninos", "con_E1_93", "media", "mediana", "pct_cero", "pct_pobre93", "hogares_compra_combinada"),
             valor = c(nrow(ep), sum(!is.na(ep$E1_93)), mean(ep$E1_93, na.rm = TRUE), median(ep$E1_93, na.rm = TRUE),
                       100 * mean(ep$E1_93 == 0, na.rm = TRUE), 100 * mean(ep$pobre93, na.rm = TRUE), length(comb))), "fase7_exposicion_1993")
saveRDS(ep, "02_Bases/exposicion_placebo.rds")
