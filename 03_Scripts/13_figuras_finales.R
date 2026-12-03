#------------------------------------------------------------------------------#
# 13_figuras_finales.R — Fase 7: figuras finales que resumen la evidencia
# (F1-F10), a partir de las bases y las tablas ya guardadas. 6,5 × 4 pulgadas,
# cairo_pdf y png a 300 dpi, etiquetas en palabras, IC 95 % con EE agrupados
# por comunidad (± t(G − 1) · EE) y una nota con n de niños y comunidades.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Salidas: 04_Resultados/Figuras/finales/F1-F10 (.pdf y .png)
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(ggplot2))
SAL <- "04_Resultados/Figuras/finales"; dir.create(SAL, recursive = TRUE, showWarnings = FALSE)
T <- function(x) read.csv(file.path("04_Resultados/Tablas", paste0(x, ".csv")))
b <- readRDS("02_Bases/base_principal.rds"); N <- nrow(b); G <- n_distinct(b$commid97)
num <- function(x, d = 0) formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ",")
nota <- function(n = N, g = G, extra = "") paste0("Nota: ", num(n), " niños en ", num(g), " comunidades. IC 95 % con errores estándar agrupados por comunidad.", extra)
ejes <- function(x) format(x, decimal.mark = ",", trim = TRUE, drop0trailing = TRUE)  # valor exacto de cada corte (sin redondear 0,25 a 0,2)
tema <- theme_classic(base_size = 10) + theme(axis.text = element_text(size = 9, colour = "black"), plot.title = element_text(size = 11, face = "bold"),
                                              plot.caption = element_text(size = 9, hjust = 0), plot.title.position = "plot", plot.caption.position = "plot")

# [IA] Guarda en pdf (cairo_pdf) y png a 300 dpi, 6,5 × 4 pulgadas |
# verificado: archivos listados al final
guardar <- function(g, nombre) {
  ggsave(file.path(SAL, paste0(nombre, ".pdf")), g, width = 6.5, height = 4, device = cairo_pdf)
  ggsave(file.path(SAL, paste0(nombre, ".png")), g, width = 6.5, height = 4, dpi = 300)
}
# [IA] Gráfico de coeficientes con IC ± t(G − 1)·EE; el orden de las filas es
# el de la tabla | verificado: con G = 293 coincide con confint de fixest
coefs <- function(d, titulo, xlab, cap, g = G) {
  if (!"g" %in% names(d)) d$g <- g  # conglomerados por fila (p. ej., 13 provincias)
  d <- d |> mutate(et = factor(et, levels = rev(et)), lo = beta - qt(.975, g - 1) * ee, hi = beta + qt(.975, g - 1) * ee)
  ggplot(d, aes(beta, et)) + geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40") +
    geom_errorbar(aes(xmin = lo, xmax = hi), width = .2, orientation = "y") + geom_point(size = 2) +
    scale_x_continuous(labels = ejes) + labs(title = titulo, x = xlab, y = NULL, caption = cap) + tema
}
XL <- "Efecto de +100 % de alza en el HAZ (DE)"

# [IA] F1: distribución de la dosis entre comunidades | verificado: 293 comunidades
com <- distinct(b, commid97, dosis)
guardar(ggplot(com, aes(dosis * 100)) + geom_histogram(binwidth = 10, boundary = 0, fill = "grey65", colour = "white") +
          geom_vline(xintercept = 100 * median(com$dosis), linetype = "dashed") +
          labs(title = "Alza del precio del arroz por comunidad, 1997-2000", x = "Alza del precio nominal del arroz (%)", y = "Comunidades",
               caption = paste0("Nota: ", num(nrow(com)), " comunidades. Línea punteada: mediana (", num(100 * median(com$dosis)), " %). Alza winsorizada en p1/p99.")) + tema, "F1_dosis")

# [IA] F2: escalera de especificaciones y panel sin choques provinciales |
# verificado: fase2_escalera.csv y fase2_benchmarks.csv
esc <- T("fase2_escalera") |> filter(!grepl("^magnitud", modelo)); pb <- T("fase2_benchmarks") |> filter(grepl("^\\(b\\)", modelo))
d2 <- tibble(et = c("Solo la dosis", "+ Controles de 1997", "+ Efectos fijos de provincia", "+ Log del precio de 1997 (principal)",
                    "Panel sin choques provinciales (literatura)"), beta = c(esc$beta, pb$beta), ee = c(esc$ee, pb$ee))
guardar(coefs(d2, "Efecto del alza al descontar los choques provinciales", XL, nota()), "F2_escalera")

# [IA] F3: placebo, efecto 1997-2000 y triple diferencia | verificado: fase3_triple.csv (fila principal)
tt <- T("fase3_triple")[1, ]
d3 <- tibble(et = c("Placebo: crecimiento 1993-1997", "Efecto: crecimiento 1997-2000", "Triple diferencia"),
             beta = c(tt$beta_pre, tt$beta_post, tt$triple_dif), ee = c(tt$ee_pre, tt$ee_post, tt$ee_triple))
guardar(coefs(d3, "Placebo antes del alza y triple diferencia", XL,
              paste0("Nota: ", num(tt$n_post), " niños (1997-2000) y ", num(tt$n_pre), " niños (1993-1997, sin los que están en ambas cohortes)\nen ", tt$comunidades,
                     " comunidades. Efectos fijos de provincia × periodo. IC 95 % agrupados por comunidad.")), "F3_placebo_triple")

# [IA] F4: sensibilidad de Rambachan y Roth | verificado: fase3_honestdid.csv
hd <- T("fase3_honestdid") |> filter(abs(Mbar * 10 - round(Mbar * 10)) < 1e-9)
guardar(ggplot(hd, aes(Mbar, ymin = ic_inf, ymax = ic_sup)) + geom_hline(yintercept = 0, linetype = "dashed", colour = "grey40") +
          geom_errorbar(width = .05) + geom_vline(xintercept = hd$Mbar_quiebre[1], linetype = "dotted") +
          scale_x_continuous(labels = ejes) + scale_y_continuous(labels = ejes) +
          labs(title = "Sensibilidad a violaciones de tendencias paralelas", x = quote(bar(M) * ": violación posterior relativa a la previa"),
               y = "IC 95 % del efecto (DE)", caption = paste0(nota(), "\nMagnitudes relativas (Rambachan y Roth, 2023). Línea punteada: quiebre en M = ",
                                                             num(hd$Mbar_quiebre[1], 2), ".")) + tema, "F4_sensibilidad")

# [IA] F5: balance estandarizado de las características de 1997 | verificado: fase3_balance.csv
et5 <- c(edad_m97 = "Edad (meses)", mujer = "Mujer", tam_hogar = "Tamaño del hogar", urbano = "Urbano", madre_mas_primaria = "Madre con más que primaria",
         ln_gpc = "Log del gasto per cápita", pobre = "Pobre", comprador_neto = "Comprador neto de arroz", productor_arroz = "Productor de arroz",
         electricidad = "Electricidad en la vivienda", agua_tuberia = "Agua por tubería en la vivienda", via_asfalto = "Vía asfaltada (comunidad)",
         electricidad_com = "Electricidad (comunidad)", agua_tuberia_com = "Agua por tubería (comunidad)", haz97 = "HAZ de 1997",
         sequia_incendio97 = "Sequía o incendio en 1997", sequia97 = "Sequía en 1997", incendio97 = "Incendio en 1997", ln_p1997 = "Log del precio del arroz en 1997")
bal <- T("fase3_balance") |> filter(prueba != "F_conjunta") |> mutate(et = et5[prueba], beta = coef * sd(b$dosis) / de, ee = ee * sd(b$dosis) / de)  # DE de la dosis entre niños, como fase6_balance_fallan.csv
fj <- T("fase3_balance") |> filter(prueba == "F_conjunta")
guardar(coefs(bal, "Balance: características de 1997 según el alza", "Diferencia en DE de la característica por +1 DE de alza",
              nota(extra = paste0("\nEfectos fijos de provincia. Prueba conjunta: F = ", num(fj$coef, 2), ", p = ", num(fj$p, 3), "."))) +
          theme(axis.text.y = element_text(size = 9)), "F5_balance")

# [IA] F6: robustez de la especificación principal | verificado: fase4_robustez.csv y fase4_wild_provincia.csv
rob <- T("fase4_robustez"); wd <- T("fase4_wild_provincia")  # fila 1: t(G − 1); fila 2: wild bootstrap
d6 <- tibble(et = c("Principal", "Alza sin winsorizar", "Solo precios por kg", "Mediana de todos los reportes", "Mediana por fuente común",
                    "Sin cambios extremos de HAZ (> 3 DE)", "Con pesos muestrales", "Con HAZ de 1997 como control",
                    "Sin fechas de nacimiento inconsistentes", "EE agrupados por distrito (143)", "EE agrupados por provincia (13)"),
             beta = c(rob$beta, wd$beta[1]), ee = c(rob$ee, wd$ee[1]),
             g = c(rep(G, nrow(rob) - 1), n_distinct(b$kabupaten), wd$conglomerados[1]))
guardar(coefs(d6, "Robustez del efecto del alza", XL, nota(extra = paste0("\nÚltimas filas: t con G − 1 gl de su agrupamiento. Con 13 provincias, wild cluster bootstrap: p = ",
                                                                         num(wd$p[2], 3), "."))),
        "F6_robustez")

# [IA] F7: efecto por exposición del hogar (E1 = 0, terciles de E1 > 0) y por
# comprador neto | verificado: fase7_grupos.csv
gr <- T("fase7_grupos")
d7 <- tibble(et = c(sprintf("No compra arroz (n = %s)", num(gr$n[1])),
                    sprintf("Exposición baja: %s-%s %% (n = %s)", num(100 * gr$E1_min[2], 0), num(100 * gr$E1_max[2], 0), num(gr$n[2])),
                    sprintf("Exposición media: %s-%s %% (n = %s)", num(100 * gr$E1_min[3], 0), num(100 * gr$E1_max[3], 0), num(gr$n[3])),
                    sprintf("Exposición alta: %s-%s %% (n = %s)", num(100 * gr$E1_min[4], 0), num(100 * gr$E1_max[4], 0), num(gr$n[4])),
                    sprintf("Comprador neto de arroz (n = %s)", num(gr$n[5])), sprintf("No comprador neto (n = %s)", num(gr$n[6]))),
             beta = gr$coef, ee = gr$ee)
guardar(coefs(d7, "Efecto del alza según el gasto del hogar en arroz comprado", XL,
              paste0("Nota: exposición = % del gasto mensual del hogar en arroz comprado en 1997 (terciles entre los que compran).\n",
                     "Especificación principal en cada grupo; ", num(sum(gr$n[1:4])), " niños. IC 95 % agrupados por comunidad.")), "F7_exposicion_grupos")

# [IA] F8: interacción dosis × exposición en (a), (b), (c) y su placebo |
# verificado: fase7_interaccion.csv
it <- T("fase7_interaccion")
pick <- c("(a) columna (4) + dosis × E1", "(b) (a) + dosis × pobre, urbano, ln gasto", "(c) (b) con EF de comunidad [prueba principal]",
          "(c) + HAZ de 1997 (acotamiento)", "placebo 1993→1997: análogo de (b)", "placebo 1993→1997: análogo de (c)")
d8 <- it[match(pick, it$modelo), ] |> transmute(et = c("(a) Principal + interacción", "(b) + Interacciones con pobreza, zona y gasto",
                                                       "(c) Efectos fijos de comunidad (prueba principal)", "(c) + HAZ de 1997 como control",
                                                       "Placebo 1993-1997, análogo de (b)", "Placebo 1993-1997, análogo de (c)"), beta = coef, ee = ee)
guardar(coefs(d8, "¿Daña más el alza donde se compraba más arroz?", "Cambio del efecto del alza por +10 pp de exposición (DE)",
              paste0("Nota: ", num(it$n[3]), " niños en ", it$comunidades[3], " comunidades en (c); placebo: ", num(it$n[it$modelo == pick[6]]),
                     " niños de la cohorte de 1993.\nExposición = % del gasto en arroz comprado. IC 95 % agrupados por comunidad.")), "F8_interaccion_exposicion")

# [IA] F9: las seis interacciones preregistradas, con su p de Holm |
# verificado: fase4_heterogeneidad.csv
het <- T("fase4_heterogeneidad")
et9 <- c(H1_edad_0a2 = "0-2 años", H2_mujer = "Mujer", H3_pobre = "Pobre", H4_urbano = "Urbano",
         H5_madre_mas_primaria = "Madre con más que primaria", H6_comprador_neto = "Comprador neto de arroz")
d9 <- het |> transmute(et = sprintf("%s (p de Holm = %s)", et9[hipotesis], num(p_holm, 2)), beta = interaccion, ee = ee_int)
guardar(coefs(d9, "Heterogeneidad preregistrada: diferencia del efecto por grupo",
              "Diferencia del efecto del alza: grupo frente al resto (DE)", nota()), "F9_heterogeneidad")

# [IA] F10 (descriptiva, D11.5): ΔHAZ medio por quintil de la dosis, neto de
# EF de provincia (ΔHAZ y dosis menos la media de su provincia, más la media de
# la muestra), para la cohorte 1997-2000 y la placebo 1993-1997 (sin los que
# están en las dos); IC 95 % agrupados por comunidad (MCO sobre indicadores de
# quintil) y recta de MCO de cada cohorte | verificado: n por cohorte en la nota
suppressPackageStartupMessages(library(fixest))
pl <- readRDS("02_Bases/base_placebo.rds") |> filter(!en_principal)
coh <- bind_rows(b |> transmute(cohorte = "Cambio 1997-2000 (después del alza)", commid97, prov, dhaz, dosis),
                 pl |> transmute(cohorte = "Cambio 1993-1997 (placebo, antes del alza)", commid97, prov, dhaz, dosis)) |>
  filter(!is.na(dosis), !is.na(dhaz)) |> group_by(cohorte) |>
  mutate(dhaz_r = dhaz - ave(dhaz, prov) + mean(dhaz), dosis_r = dosis - ave(dosis, prov) + mean(dosis), quintil = ntile(dosis_r, 5)) |> ungroup()
q10 <- bind_rows(lapply(split(coh, coh$cohorte), function(d) {
  m <- feols(dhaz_r ~ 0 + i(quintil), d, cluster = ~commid97); g <- n_distinct(d$commid97)
  tibble(cohorte = d$cohorte[1], quintil = 1:5, x = tapply(d$dosis_r, d$quintil, mean), y = unname(coef(m)), ee = unname(se(m)),
         lo = y - qt(.975, g - 1) * ee, hi = y + qt(.975, g - 1) * ee, n = nrow(d), g = g)
}))
ver(q10, "F10: ΔHAZ medio por quintil de la dosis, neto de provincia")
n10 <- distinct(q10, cohorte, n, g)
guardar(ggplot(q10, aes(100 * x, y, colour = cohorte)) + geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60") +
          geom_smooth(data = coh, aes(100 * dosis_r, dhaz_r), method = "lm", formula = y ~ x, se = FALSE, linewidth = .6) +
          geom_errorbar(aes(x = 100 * x + ifelse(grepl("1997-2000", cohorte), 1, -1), ymin = lo, ymax = hi), width = 2) +  # desplazamiento de ±1 punto para que no se tapen
          geom_point(aes(x = 100 * x + ifelse(grepl("1997-2000", cohorte), 1, -1)), size = 2) +
          scale_colour_manual(values = c("grey55", "black"), name = NULL) + scale_x_continuous(labels = ejes) + scale_y_continuous(labels = ejes) +
          labs(title = "Crecimiento según el alza del arroz, dentro de provincia", x = "Alza del precio del arroz, neta de la provincia (%)",
               y = "Cambio del HAZ, neto (DE)",
               caption = with(n10, paste0("Nota: puntos = media por quintil del alza; líneas = recta de MCO.\n",
                                          num(n[grepl("1997-2000", cohorte)]), " niños en ", g[grepl("1997-2000", cohorte)], " comunidades (1997-2000) y ",
                                          num(n[!grepl("1997-2000", cohorte)]), " niños en ", g[!grepl("1997-2000", cohorte)], " comunidades (1993-1997).\n",
                                          "IC 95 % con errores estándar agrupados por comunidad."))) +
          tema + theme(legend.position = "bottom", legend.text = element_text(size = 9)), "F10_quintiles_dosis")
cat("Figuras finales:", paste(list.files(SAL, pattern = "png$"), collapse = ", "), "\n")
