#------------------------------------------------------------------------------#
# 09_figuras.R — Fase 5: figuras de trabajo (no finales) que resumen la
# evidencia, a partir de las bases y de las tablas ya guardadas.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Salidas: Figuras/f1_dosis.*, f2_balance.*, f3_benchmarks.*, f4_placebo_sensibilidad.*,
#          f5_robustez.*, f6_heterogeneidad.*
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(ggplot2))
T <- function(x) read.csv(file.path("04_Resultados/Tablas", paste0(x, ".csv")))
guardar <- function(g, nombre, w = 7, h = 4.5) {  # cairo_pdf para que salgan β, Δ y →
  ggsave(file.path("04_Resultados/Figuras", paste0(nombre, ".pdf")), g, width = w, height = h, device = cairo_pdf)
  ggsave(file.path("04_Resultados/Figuras", paste0(nombre, ".png")), g, width = w, height = h, dpi = 150)
}
tema <- theme_classic(base_size = 10)
coefplot <- function(d, y, titulo, xlab = "β (HAZ por +100 % de alza), IC 95 %") ggplot(d, aes(beta, reorder(.data[[y]], -orden))) +
  geom_vline(xintercept = 0, linetype = "dashed") + geom_pointrange(aes(xmin = beta - 1.96 * ee, xmax = beta + 1.96 * ee)) +
  labs(x = xlab, y = NULL, title = titulo) + tema

# [IA] F1: distribución de la dosis entre comunidades de la muestra |
# verificado: n = 293 comunidades
b <- readRDS("02_Bases/base_principal.rds"); com <- distinct(b, commid97, dosis, prov)
guardar(ggplot(com, aes(dosis)) + geom_histogram(binwidth = .1, boundary = 0, fill = "grey60", colour = "white") +
          geom_vline(xintercept = median(com$dosis), linetype = "dashed") +
          labs(x = "Alza proporcional del precio del arroz 1997→2000 (1 = +100 %), winsorizada", y = "Comunidades",
               title = sprintf("Dosis en %d comunidades (mediana %.2f)", nrow(com), median(com$dosis))) + tema, "f1_dosis")

# [IA] F2: balance, coeficiente estandarizado (coef × DE de la dosis / DE de la
# variable) | verificado: mismas cifras que fase3_balance.csv
bal <- T("fase3_balance") |> filter(prueba != "F_conjunta") |>
  mutate(beta = coef * sd(b$dosis) / de, ee = ee * sd(b$dosis) / de, orden = row_number())
guardar(coefplot(bal, "prueba", "Balance: característica de 1997 sobre la dosis (EF de provincia)",
                 "Cambio en DE de la característica por 1 DE de dosis, IC 95 %"), "f2_balance", h = 5.5)

# [IA] F3: benchmarks frente a la escalera | verificado: fase2_*.csv
esc <- T("fase2_escalera") |> filter(!grepl("^magnitud", modelo))
bm <- T("fase2_benchmarks") |> filter(grepl("^\\(b\\)", modelo))
d3 <- bind_rows(esc, bm) |> mutate(orden = row_number())
guardar(coefplot(d3, "modelo", "Escalera de especificaciones y panel sin choques provinciales"), "f3_benchmarks")

# [IA] F4: placebo, β_post y triple diferencia, y sensibilidad de Rambachan y
# Roth | verificado: fase3_triple.csv y fase3_honestdid.csv
tt <- T("fase3_triple")[1, ]
d4 <- tibble(modelo = c("placebo 1993→1997 (β_pre)", "1997→2000 (β_post)", "triple diferencia"),
             beta = c(tt$beta_pre, tt$beta_post, tt$triple_dif), ee = c(tt$ee_pre, tt$ee_post, tt$ee_triple), orden = 1:3)
guardar(coefplot(d4, "modelo", "Placebo y triple diferencia"), "f4a_placebo")
hd <- T("fase3_honestdid")
guardar(ggplot(hd, aes(Mbar, ymin = ic_inf, ymax = ic_sup)) + geom_errorbar(width = .03) + geom_hline(yintercept = 0, linetype = "dashed") +
          geom_vline(xintercept = hd$Mbar_quiebre[1], linetype = "dotted") +
          labs(x = "M̄ (magnitud relativa de la violación de tendencias)", y = "IC 95 % de β_post",
               title = sprintf("Sensibilidad de Rambachan y Roth (quiebre en M̄ = %.2f)", hd$Mbar_quiebre[1])) + tema, "f4b_sensibilidad")

# [IA] F5: robustez | verificado: fase4_robustez.csv
rob <- T("fase4_robustez") |> mutate(orden = row_number())
guardar(coefplot(rob, "variante", "Robustez de la especificación principal"), "f5_robustez", w = 8, h = 5)

# [IA] F6: heterogeneidad, β por grupo | verificado: fase4_heterogeneidad.csv
het <- T("fase4_heterogeneidad")
d6 <- bind_rows(het |> transmute(grupo = paste(hipotesis, "= sí"), beta = beta_G1, ee = ee_G1, p_holm),
                het |> transmute(grupo = paste(hipotesis, "= no"), beta = beta_G0, ee = ee_G0, p_holm)) |>
  arrange(grupo) |> mutate(orden = row_number())
guardar(coefplot(d6, "grupo", "Heterogeneidad preregistrada (ninguna interacción con p de Holm < 0,05)"), "f6_heterogeneidad", h = 5)
cat("Figuras guardadas:", length(list.files("04_Resultados/Figuras")), "archivos\n")
