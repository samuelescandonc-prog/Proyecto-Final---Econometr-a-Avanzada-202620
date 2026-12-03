#------------------------------------------------------------------------------#
# 04_x1997.R — Características de 1997 (antes del alza) de los niños de la
# cohorte principal, sus hogares y sus comunidades. Ninguna variable es
# posterior a 1997 (no entran programas de la red de protección de 1998+).
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Códigos (codebooks hh97bk.pdf, hh97b2.pdf, cf97bk1.pdf): ar01a 1/4/5 =
# miembro; ar16 3-9 = más que primaria; sc05 1 = urbano; kr11 1 = electricidad;
# kr13 1 = agua por tubería; bk1 a8 1 = vía de asfalto o cemento; c1_1a 1 =
# agua de tubería en la comunidad; bk1_e2 e10evt 1 = incendio, 5 = sequía.
# Salidas: 02_Bases/x_1997.rds
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
HH <- "Household Data"

# [IA] Línea de pobreza oficial de diciembre de 1997 (Rp por persona al mes),
# por provincia y zona. Fuente: Widyanti, W., A. Suryahadi, S. Sumarto y A.
# Yumna (2009), "The Relationship between Chronic Poverty and Household
# Dynamics: Evidence from Indonesia", SMERU Working Paper, Appendix 1
# "Regional Poverty Lines (Monthly Rupiah Per Capita)", columna 1997, p. 18
# impresa (p. 23 del PDF); método en la p. 5 (deflactan a dic-1997 las líneas
# de dic-2000 de Strauss et al. 2004 con un IPC reponderado a 80 % de
# alimentos, mismo deflactor urbano y rural). Códigos de provincia de BPS. |
# verificado: tres valores al azar contra el PDF (bloque siguiente)
lineas <- tribble(
  ~prov, ~nombre,               ~urbano, ~rural,
  12, "North Sumatra",            39496, 38260,
  13, "West Sumatra",             36275, 32811,
  16, "South Sumatra",            40381, 37911,
  18, "Lampung",                  41837, 36881,
  31, "Jakarta",                  54280, NA,
  32, "West Java",                45892, 40974,
  33, "Central Java",             42165, 37329,
  34, "Yogyakarta",               46839, 39213,
  35, "East Java",                41571, 39737,
  51, "Bali",                     46962, 43734,
  52, "West Nusa Tenggara",       38909, 40072,
  63, "South Kalimantan",         42768, 37026,
  73, "South Sulawesi",           40949, 38557)

# [IA] Contraste de tres valores al azar contra el texto del PDF (ruta en la
# variable de entorno SMERU_PDF; el PDF no se guarda en el proyecto) |
# verificado: la línea de la provincia en la p. 23 contiene el número
pdf <- Sys.getenv("SMERU_PDF")
if (nzchar(pdf) && file.exists(pdf) && requireNamespace("pdftools", quietly = TRUE)) {
  pag <- strsplit(pdftools::pdf_text(pdf)[23], "\n")[[1]]
  larga <- pivot_longer(lineas, c(urbano, rural), names_to = "zona", values_to = "linea") |> filter(!is.na(linea))
  for (i in sample(nrow(larga), 3)) {
    fila <- grep(larga$nombre[i], pag, value = TRUE)[1]
    ok <- grepl(format(larga$linea[i], big.mark = ","), fila, fixed = TRUE)
    cat(sprintf("Línea %s %s = %s | en el PDF (p. 23): %s | coincide: %s\n", larga$nombre[i], larga$zona[i],
                format(larga$linea[i], big.mark = ","), trimws(gsub("\\s+", " ", fila)), ok))
    stopifnot(ok)
  }
} else cat("PDF de SMERU no disponible en esta corrida (SMERU_PDF); el contraste queda en 07_Log/fase_1.log.\n")

# [IA] Niños de la cohorte principal y su hogar de 1997 | verificado: 3.851
pt <- leer("IFLS3", HH, "ptrack") |> filter(member97 %in% 1, as.numeric(age_97) <= 5) |>
  transmute(pidlink, hhid97, pid97, mujer = sex == 3, pw00usxa)
ar <- leer("IFLS2", paste0(HH, "/hh97bk"), "bk_ar1")
miembros <- ar |> filter(ar01a %in% c(1, 4, 5))
madre <- pt |> left_join(ar |> select(hhid97, pid97, ar11), by = c("hhid97", "pid97")) |>
  left_join(miembros |> transmute(hhid97, ar11 = pid97, ed_madre = ar16), by = c("hhid97", "ar11")) |>
  transmute(pidlink, madre_mas_primaria = ifelse(ed_madre %in% 1:9, ed_madre %in% 3:9, NA))
cat(sprintf("Niños: %d | con madre en el hogar y educación válida: %d\n", nrow(pt), sum(!is.na(madre$madre_mas_primaria))))

# [IA] Gasto mensual per cápita del hogar: alimentos (comprados + propios) de
# la semana × 30/7, no alimentos del mes, no alimentos del año / 12, educación
# del año / 12 y arriendo (pagado o imputado); solo montos con respuesta
# válida (x = 1), el resto cuenta 0 | verificado: mediana impresa
suma <- function(d, v, x) d |> mutate(m = ifelse(.data[[x]] %in% 1, .data[[v]], 0)) |> group_by(hhid97) |> summarise(m = sum(m, na.rm = TRUE))
ks1 <- leer("IFLS2", paste0(HH, "/hh97b1"), "b1_ks1")
k0 <- leer("IFLS2", paste0(HH, "/hh97b1"), "b1_ks0")
kr <- leer("IFLS2", paste0(HH, "/hh97b2"), "b2_kr")
gasto <- suma(ks1, "ks02", "ks02x") |> rename(alim_c = m) |>
  full_join(suma(ks1, "ks03", "ks03x") |> rename(alim_p = m), by = "hhid97") |>
  full_join(suma(leer("IFLS2", paste0(HH, "/hh97b1"), "b1_ks2"), "ks06", "ks06x") |> rename(nal_mes = m), by = "hhid97") |>
  full_join(suma(leer("IFLS2", paste0(HH, "/hh97b1"), "b1_ks3"), "ks08", "ks08x") |> rename(nal_anio = m), by = "hhid97") |>
  full_join(k0 |> transmute(hhid97, educ = rowSums(cbind(ifelse(ks10aax %in% 1, ks10aa, 0), ifelse(ks11aax %in% 1, ks11aa, 0),
                                                       ifelse(ks12aax %in% 1, ks12aa, 0)), na.rm = TRUE)), by = "hhid97") |>
  full_join(kr |> transmute(hhid97, arriendo = ifelse(kr04x %in% 1, kr04, ifelse(kr05x %in% 1, kr05, 0))), by = "hhid97") |>
  mutate(across(-hhid97, ~ coalesce(.x, 0)),
         gasto_mes = (alim_c + alim_p) * 30 / 7 + nal_mes + (nal_anio + educ) / 12 + arriendo) |>
  left_join(count(miembros, hhid97, name = "tam_hogar"), by = "hhid97") |>
  mutate(gpc = ifelse(gasto_mes > 0, gasto_mes / tam_hogar, NA))
arroz <- ks1 |> filter(ks1type == "A") |>
  transmute(hhid97, compra = ifelse(ks02x %in% 1, ks02, NA), propio = ifelse(ks03x %in% 1, ks03, NA),
            comprador_neto = compra > coalesce(propio, 0), productor_arroz = propio > 0)
cat(sprintf("Hogares con gasto: %d | gasto per cápita mediano: Rp %.0f/mes\n", sum(!is.na(gasto$gpc)), median(gasto$gpc, na.rm = TRUE)))

# [IA] Ubicación (provincia, kabupaten, urbano), vivienda, comunidad de 1997
# y pobreza | verificado: pobreza en la muestra impresa abajo
sc <- leer("IFLS2", paste0(HH, "/hh97bk"), "bk_sc") |>
  transmute(hhid97, prov = sc01, kabupaten = sprintf("%02d%02d", as.integer(sc01), as.integer(sc02)), urbano = ifelse(sc05 %in% 1:2, sc05 == 1, NA))
viv <- kr |> transmute(hhid97, electricidad = ifelse(kr11 %in% c(1, 3), kr11 == 1, NA),
                       agua_tuberia = ifelse(kr13 %in% 1:10, kr13 == 1, NA))
ht <- leer("IFLS3", HH, "htrack") |> filter(commid97 != "") |> distinct(hhid97, commid97)  # un hogar de 1997 puede tener varias filas (split-off de 2000)
stopifnot(!anyDuplicated(ht$hhid97))
hog <- sc |> left_join(viv, by = "hhid97") |> left_join(gasto |> select(hhid97, tam_hogar, gpc), by = "hhid97") |>
  left_join(arroz |> select(hhid97, comprador_neto, productor_arroz), by = "hhid97") |> left_join(ht, by = "hhid97") |>
  left_join(lineas |> select(prov, urbano_l = urbano, rural_l = rural), by = "prov") |>
  mutate(linea = ifelse(urbano %in% TRUE, urbano_l, ifelse(urbano %in% FALSE, rural_l, NA)),
         pobre = gpc < linea, ln_gpc = log(gpc)) |> select(-urbano_l, -rural_l)

bk1 <- leer("IFLS2", "Community Data", "bk1") |>
  transmute(commid97, via_asfalto = ifelse(a8 %in% 1:9, a8 == 1, NA), electricidad_com = ifelse(b1 %in% c(1, 3), b1 == 1, NA),
            agua_tuberia_com = ifelse(c1_1a %in% c(1, 3), c1_1a == 1, NA)) |> distinct(commid97, .keep_all = TRUE)
ev <- leer("IFLS2", "Community Data", "bk1_e2") |> filter(e10a %in% 1997) |> group_by(commid97) |>
  summarise(sequia97 = any(e10evt %in% 5), incendio97 = any(e10evt %in% 1))
com <- bk1 |> left_join(ev, by = "commid97") |>
  mutate(across(c(sequia97, incendio97), ~ coalesce(.x, FALSE)), sequia_incendio97 = sequia97 | incendio97)
cat(sprintf("Comunidades en bk1: %d | con sequía en 1997: %d | con incendio en 1997: %d | con alguno: %d\n",
            nrow(com), sum(com$sequia97), sum(com$incendio97), sum(com$sequia_incendio97)))

# [IA] Base de controles por niño (un renglón por pidlink) | verificado: stopifnot
x <- pt |> left_join(madre, by = "pidlink") |> left_join(hog, by = "hhid97") |> left_join(com, by = "commid97")
stopifnot(!anyDuplicated(x$pidlink), nrow(x) == nrow(pt))
cat(sprintf("Niños con comunidad IFLS en 1997: %d | pobres (entre los que tienen gasto): %.1f %% | comprador neto: %.1f %%\n",
            sum(!is.na(x$commid97)), 100 * mean(x$pobre, na.rm = TRUE), 100 * mean(x$comprador_neto, na.rm = TRUE)))
saveRDS(x, "02_Bases/x_1997.rds")
