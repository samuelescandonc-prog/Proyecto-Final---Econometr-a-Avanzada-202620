#------------------------------------------------------------------------------#
# 06_principal.R — Fase 2: escalera de especificaciones (forma en diferencias),
# equivalencia diferencias/panel, magnitud económica y benchmarks.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Parámetro: β = cambio en ΔHAZ (1997→2000) por +100 % de alza del precio del
# arroz en la comunidad (dosis = 1), efecto bajo el supuesto de tendencias
# paralelas condicionales (fuerte) y linealidad. EE agrupados por comunidad.
# Salidas: Tablas/fase2_escalera.csv, fase2_equivalencia.csv, fase2_benchmarks.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")
suppressPackageStartupMessages(library(fixest))
b <- readRDS("02_Bases/base_principal.rds")
X <- c("edad_m97", "mujer", "tam_hogar", "urbano", "madre_mas_primaria", "ln_gpc", "pobre", "comprador_neto",
       "productor_arroz", "electricidad", "agua_tuberia", "via_asfalto", "electricidad_com", "agua_tuberia_com",
       grep("^falta_", names(b), value = TRUE))
xs <- paste(X, collapse = " + ")
fila <- function(m, nombre, coef = "dosis") {
  ct <- coeftable(m)[coef, ]; ic <- confint(m)[coef, ]
  tibble(modelo = nombre, beta = ct[1], ee = ct[2], ic_inf = ic[[1]], ic_sup = ic[[2]], p = ct[4],
         n = nobs(m), comunidades = fixest::fitstat(m, "g")[[1]][[1]] %||% NA)
}
`%||%` <- function(a, b) if (is.null(a)) b else a
G <- n_distinct(b$commid97)
cat(sprintf("Muestra: %d niños, %d comunidades (conglomerados >= 30: %s), %d provincias\n", nrow(b), G, G >= 30, n_distinct(b$prov)))

# [IA] Escalera (1)-(4) en diferencias, misma muestra y EE agrupados por
# comunidad (corrección por defecto de fixest) | verificado: n idéntico (stopifnot)
f <- list(
  "(1) solo dosis"                      = as.formula("dhaz ~ dosis"),
  "(2) + controles 1997"                = as.formula(paste("dhaz ~ dosis +", xs)),
  "(3) + EF de provincia"               = as.formula(paste("dhaz ~ dosis +", xs, "| prov")),
  "(4) + ln P1997 (principal)"          = as.formula(paste("dhaz ~ dosis + ln_p1997 +", xs, "| prov")))
mods <- lapply(f, feols, data = b, cluster = ~commid97)
esc <- bind_rows(Map(function(m, k) fila(m, k), mods, names(mods))) |> mutate(comunidades = G)
stopifnot(all(esc$n == nrow(b)))
ver(esc, "Escalera de especificaciones (β por +100 % de alza)")
cat(sprintf("Cambio de β al agregar EF de provincia: (2) %.3f -> (3) %.3f (diferencia %.3f)\n", esc$beta[2], esc$beta[3], esc$beta[3] - esc$beta[2]))
m4 <- mods[[4]]; beta <- esc$beta[4]; ee <- esc$ee[4]

# [IA] Magnitud de la columna (4). DE de la talla de referencia OMS a la edad
# y el sexo de cada niño en 2000 = M·S de las tablas LMS (L = 1 en talla):
# anthro (< 60 m, por día) y anthroplus (>= 60 m, por mes) | verificado: DE en
# cm entre 3 y 6 cm para 3-8 años
lms0 <- anthro:::growthstandards_lenanthro; lms1 <- anthroplus:::hfa_growth_standards
sexo <- ifelse(b$mujer, 2, 1)
de0 <- with(lms0, (m * s)[match(paste(sexo, round(b$edad_m00 * 30.4375)), paste(sex, age))])
de1 <- with(lms1, (m * s)[match(paste(sexo, round(b$edad_m00)), paste(sex, age))])
de_cm <- ifelse(b$edad_m00 < 60, de0, de1)
stopifnot(!anyNA(de_cm), all(de_cm > 2 & de_cm < 8))
q <- quantile(b$dosis, c(.1, .5, .9))
mag <- tibble(
  medida = c("beta_HAZ_por_100pct", "beta_cm_por_100pct", "DE_ref_OMS_cm_2000_media",
             "efecto_dosis_mediana_HAZ", "efecto_dosis_mediana_cm", "efecto_p90_menos_p10_HAZ", "efecto_p90_menos_p10_cm",
             "beta_sobre_DE_dhaz", "beta_sobre_HAZ_medio_1997", "dosis_p10", "dosis_mediana", "dosis_p90"),
  valor = c(beta, beta * mean(de_cm), mean(de_cm), beta * q[2], beta * q[2] * mean(de_cm),
            beta * (q[3] - q[1]), beta * (q[3] - q[1]) * mean(de_cm), beta / sd(b$dhaz), beta / mean(b$haz97), q[1], q[2], q[3]))
ver(mag, "Magnitud de la columna (4) (aproximación: β × DE media de la talla de referencia OMS en 2000)")
tabla(bind_rows(esc, tibble(modelo = paste0("magnitud_", mag$medida), beta = mag$valor)), "fase2_escalera")

# [IA] Equivalencia diferencias/panel: panel largo con EF de niño y de
# provincia × año. β idéntico (stopifnot); EE con la misma corrección de
# muestra pequeña (sin ajuste por K, con G/(G-1)) en las dos formas |
# verificado: diferencias impresas
largo <- bind_rows(b |> mutate(anio = 1997, haz = haz97), b |> mutate(anio = 2000, haz = haz00)) |>
  mutate(post = as.numeric(anio == 2000))
fpanel <- as.formula(paste("haz ~ dosis:post + ln_p1997:post +", paste0(X, ":post", collapse = " + "), "| pidlink + prov^anio"))
SSC <- ssc(K.adj = FALSE, G.adj = TRUE)
dif_ssc <- feols(f[[4]], b, cluster = ~commid97, ssc = SSC)
pan_ssc <- feols(fpanel, largo, cluster = ~commid97, ssc = SSC)
pan_def <- feols(fpanel, largo, cluster = ~commid97)
eq <- bind_rows(fila(m4, "diferencias, corrección por defecto"), fila(pan_def, "panel, corrección por defecto", "dosis:post"),
                fila(dif_ssc, "diferencias, ssc(K.adj = FALSE)"), fila(pan_ssc, "panel, ssc(K.adj = FALSE)", "dosis:post")) |>
  mutate(comunidades = G)
ver(eq, "Equivalencia diferencias/panel")
stopifnot(abs(eq$beta[1] - eq$beta[2]) < 1e-8, abs(eq$ee[3] - eq$ee[4]) < 1e-6)
cat(sprintf("β idéntico (|dif| = %.2e). Con la misma corrección, |dif EE| = %.2e. Con la corrección por defecto los EE difieren (%.4f vs %.4f) porque el ajuste (n-1)/(n-K) cuenta K distinto: el panel tiene 2n observaciones y absorbe los EF de niño.\n",
            abs(eq$beta[1] - eq$beta[2]), abs(eq$ee[3] - eq$ee[4]), eq$ee[1], eq$ee[2]))
tabla(eq, "fase2_equivalencia")

# [IA] Benchmarks: (a) diferencia ingenua del HAZ de 2000 entre comunidades del
# tercio de mayor y de menor alza (terciles entre comunidades); (b) panel con EF
# de niño y de año, sin choques provincia × año | verificado: n y comunidades
ter <- b |> distinct(commid97, dosis) |> mutate(tercil = ntile(dosis, 3))
bt <- b |> left_join(ter |> select(commid97, tercil), by = "commid97") |> filter(tercil %in% c(1, 3)) |> mutate(alto = tercil == 3)
ma <- feols(haz00 ~ alto, bt, cluster = ~commid97)
dd <- diff(tapply(bt$dosis, bt$alto, mean))
mb <- feols(as.formula(paste("haz ~ dosis:post + ln_p1997:post +", paste0(X, ":post", collapse = " + "), "| pidlink + anio")),
            largo, cluster = ~commid97)
bm <- bind_rows(fila(ma, "(a) ingenuo: HAZ 2000, tercio alto - tercio bajo", "altoTRUE") |> mutate(comunidades = n_distinct(bt$commid97)),
                tibble(modelo = "(a) escalado por la diferencia de dosis entre tercios", beta = coef(ma)[["altoTRUE"]] / dd, ee = se(ma)[["altoTRUE"]] / dd,
                       n = nobs(ma), comunidades = n_distinct(bt$commid97)),
                fila(mb, "(b) panel EF niño + año, sin provincia × año", "dosis:post") |> mutate(comunidades = G),
                esc[4, ])
ver(bm, "Benchmarks frente a la principal")
cat(sprintf("Diferencia de dosis media entre el tercio alto y el bajo: %.3f. El benchmark (b) equivale a la columna (2) más ln P1997, sin efectos fijos de provincia: es el diseño típico de la literatura y el contraste directo con la principal.\n", dd))
tabla(bm, "fase2_benchmarks")

# [IA] Diagnóstico (no cambia la principal): columna (4) con las otras dos
# construcciones de la dosis, cada una con su propio ln P1997 | verificado: n
for (k in c("i_mediana_todos", "ii_por_fuente_comun")) {
  d <- b |> mutate(dosis = .data[[paste0("dosis_", k)]], ln_p1997 = log(.data[[paste0("p1997_", k)]])) |> filter(!is.na(dosis))
  m <- feols(f[[4]], d, cluster = ~commid97)
  cat(sprintf("Diagnóstico, dosis %s: β = %.3f (EE %.3f, p = %.3f), n = %d\n", k, coef(m)["dosis"], se(m)["dosis"], pvalue(m)["dosis"], nobs(m)))
}
