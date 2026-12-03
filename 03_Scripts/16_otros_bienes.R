#------------------------------------------------------------------------------#
# 16_otros_bienes.R — Fase 11 (robustez y descriptivo): ¿arroz o crisis local?
# Cambio de precio 1997→2000 de azúcar, aceite de cocina y kerosene con las
# reglas del arroz, índice simple, columna (4) con el índice como control, con
# el precio relativo del arroz y con el índice como «dosis». Además, el
# benchmark HAZ 2000 sobre la dosis en la misma escala que β.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Códigos (cf97pos.pdf, cf97bk2.pdf, ifls2000_cf_POS.cbk, ifls2000_cf_BK2.cbk):
# posyandu htype 14 azúcar, 13 aceite, 29 (1997) / 28 (2000) kerosene; mercado
# hpj3type 5 azúcar (kg), 7 aceite (litro), 10 kerosene (litro). Reglas: D11.1-D11.5.
# Salidas: Tablas/fase11_bienes.csv, fase11_regresiones.csv, fase11_benchmark.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(fixest))
setFixest_notes(FALSE)
bienes <- tibble(bien = c("azucar", "aceite", "kerosene"), pos97 = c(14, 13, 29), pos00 = c("14", "13", "28"),
                 mer = c("5", "7", "10"), base = c("kg", "litro", "litro"))

# [IA] Reportes válidos de cada bien, fuente y año (mismas reglas que el
# arroz) | verificado: conteos por bien, año y unidad impresos
p7 <- leer("IFLS2", "Community Data", "pos_h") |> filter(h01x == 1, h01 > 0, h02 %in% 1:2) |>
  inner_join(bienes |> select(bien, htype = pos97), by = "htype") |>
  transmute(bien, commid = substr(fcode, 1, 4), anio = 1997, fuente = "posyandu", unidad = c("kg", "litro")[h02], p = h01)
m7 <- leer("IFLS2", "Community Data", "bk2_hpj") |> filter(hpj5x == 1, hpj5 > 0) |> mutate(hpj3type = as.character(hpj3type)) |>
  inner_join(bienes |> select(bien, hpj3type = mer, base), by = "hpj3type") |>
  transmute(bien, commid = commid97, anio = 1997, fuente = "mercado", unidad = base, p = hpj5)
p0 <- leer("IFLS3", "Community Data", "pos_h") |> filter(h01 > 0, h01 < 99997, h02 %in% 1:2) |>
  inner_join(bienes |> select(bien, htype = pos00), by = "htype") |>
  transmute(bien, commid = as.character(commid00), anio = 2000, fuente = "posyandu", unidad = c("kg", "litro")[h02], p = h01)
h0 <- leer("IFLS3", "Community Data", "bk2_hpj") |> mutate(hpj3type = as.character(hpj3type)) |>
  inner_join(bienes |> select(bien, hpj3type = mer, base), by = "hpj3type")
m0 <- bind_rows(lapply(list(c("hpj5", "hpj5x"), c("hpj13", "hpj13x"), c("hpj21", "hpj21x")), function(v)
  tibble(bien = h0$bien, commid = as.character(h0$commid00), unidad = h0$base, p = h0[[v[1]]], x = h0[[v[2]]]))) |>
  filter(x == 1, p > 0) |> transmute(bien, commid, anio = 2000, fuente = "mercado", unidad, p)
rep <- bind_rows(p7, m7, p0, m0) |> left_join(bienes |> select(bien, base), by = "bien")
stopifnot(all(rep$p < 1e90), all(nchar(rep$commid) == 4))
cat("Reportes válidos por bien, año y unidad:\n"); print(with(rep, table(paste(bien, anio), unidad)))

# [IA] Unidad base por bien; el posyandu en la otra unidad se convierte con un
# factor estimado en los datos (mediana de m_base / m_otra en las
# comunidades-año con ambas) | verificado: factores impresos
fac <- rep |> group_by(bien, commid, anio, unidad) |> summarise(m = median(p), .groups = "drop") |>
  left_join(bienes |> select(bien, base), by = "bien") |> group_by(bien, commid, anio) |>
  filter(n_distinct(unidad) == 2) |> summarise(r = m[unidad == base] / m[unidad != base], .groups = "drop") |>
  group_by(bien) |> summarise(factor = median(r), n_com_anio = n())
ver(fac, "Factores de conversión a la unidad base (precio base / precio otra unidad)")
rep <- rep |> left_join(fac |> select(bien, factor), by = "bien") |>
  mutate(pb = ifelse(unidad == base, p, p * coalesce(factor, NA)))

# [IA] Precio por comunidad-año (mediana), cambio proporcional por bien
# winsorizado p1/p99, e índice = promedio de los bienes disponibles (>= 2) |
# verificado: comunidades y medianas por bien
cam <- rep |> filter(!is.na(pb)) |> group_by(bien, commid, anio) |> summarise(precio = median(pb), .groups = "drop") |>
  pivot_wider(names_from = anio, values_from = precio, names_prefix = "p") |> filter(!is.na(p1997), !is.na(p2000)) |>
  group_by(bien) |> mutate(cambio = wins(p2000 / p1997 - 1)) |> ungroup()
res_b <- cam |> group_by(bien) |> summarise(comunidades = n(), p1997_mediana = median(p1997), p2000_mediana = median(p2000),
                                            cambio_mediana = median(cambio), cambio_media = mean(cambio)) |>
  left_join(fac, by = "bien")
ind <- cam |> group_by(commid) |> summarise(n_bienes = n(), indice = ifelse(n() >= 2, mean(cambio), NA)) |> filter(!is.na(indice))

# [IA] Base de niños con índice; correlación dosis-índice dentro de provincia
# entre comunidades | verificado: n y comunidades impresos
b <- readRDS("02_Bases/base_principal.rds") |> left_join(ind, by = c("commid97" = "commid")) |>
  mutate(dosis_rel = dosis - indice)
bi <- filter(b, !is.na(indice))
cc <- bi |> distinct(commid97, prov, dosis, indice)
rp <- function(v) resid(lm(as.formula(paste(v, "~ factor(prov)")), cc))
cor_tot <- cor(cc$dosis, cc$indice); cor_prov <- cor(rp("dosis"), rp("indice"))
cat(sprintf("\nComunidades de la muestra con índice: %d de %d (niños: %d) | correlación dosis-índice: total %.3f, dentro de provincia %.3f\n",
            nrow(cc), n_distinct(b$commid97), nrow(bi), cor_tot, cor_prov))
ver(res_b, "Cambio de precio 1997→2000 de otros bienes (mismas reglas que el arroz)")
cat(sprintf("Índice (comunidades de la muestra): media %.3f, mediana %.3f | dosis del arroz en esas comunidades: media %.3f\n",
            mean(cc$indice), median(cc$indice), mean(cc$dosis)))
tabla(bind_rows(res_b, tibble(bien = c("indice", "cor_dosis_indice_total", "cor_dosis_indice_dentro_provincia"),
                              comunidades = c(nrow(cc), nrow(cc), nrow(cc)),
                              cambio_mediana = c(median(cc$indice), cor_tot, cor_prov), cambio_media = c(mean(cc$indice), NA, NA))), "fase11_bienes")

# [IA] Columna (4) en la submuestra con índice y las variantes (a)-(c) |
# verificado: la (4) en la muestra completa reproduce −0,320
X <- c("edad_m97", "mujer", "tam_hogar", "urbano", "madre_mas_primaria", "ln_gpc", "pobre", "comprador_neto",
       "productor_arroz", "electricidad", "agua_tuberia", "via_asfalto", "electricidad_com", "agua_tuberia_com",
       grep("^falta_", names(b), value = TRUE))
F4 <- function(d = "dosis", extra = "") as.formula(paste("dhaz ~", d, "+ ln_p1997 +", paste(X, collapse = " + "), extra, "| prov"))
fila <- function(m, nombre, term, dd) tibble(modelo = nombre, termino = term, coef = coef(m)[[term]], ee = se(m)[[term]],
                                             p = pvalue(m)[[term]], n = nobs(m), comunidades = n_distinct(dd$commid97))
ma <- feols(F4(extra = "+ indice"), bi, cluster = ~commid97)
rg <- bind_rows(fila(feols(F4(), b, cluster = ~commid97), "(4) muestra completa", "dosis", b),
                fila(feols(F4(), bi, cluster = ~commid97), "(4) comunidades con índice", "dosis", bi),
                fila(ma, "(a) (4) + cambio del índice: arroz", "dosis", bi),
                fila(ma, "(a) (4) + cambio del índice: índice", "indice", bi),
                fila(feols(F4("dosis_rel"), bi, cluster = ~commid97), "(b) precio relativo del arroz como dosis", "dosis_rel", bi),
                fila(feols(F4("indice"), bi, cluster = ~commid97), "(c) cambio del índice como dosis", "indice", bi))
stopifnot(abs(rg$coef[1] + 0.3203617) < 1e-6)
ver(rg, "¿Arroz o crisis local? (por +100 % de cambio de precio; EE agrupados por comunidad)"); tabla(rg, "fase11_regresiones")

# [IA] Benchmark en la misma escala que β: HAZ 2000 sobre la dosis, sin
# controles ni EF, los 2.472 niños | verificado: n = 2.472
mb <- feols(haz00 ~ dosis, b, cluster = ~commid97)
bm <- fila(mb, "HAZ 2000 sobre la dosis, sin controles ni EF", "dosis", b)
ver(bm, "Benchmark en la escala de β"); tabla(bm, "fase11_benchmark")
