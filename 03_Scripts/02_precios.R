#------------------------------------------------------------------------------#
# 02_precios.R — Precio del arroz por comunidad en 1997 y 2000 y dosis
# (cambio proporcional 1997→2000). Compara tres construcciones del precio y
# marca las comunidades con precios de 1997 levantados en 1998.
#
# Econometría Avanzada (ECON 4301), Uniandes, 2026-2 · Trabajo final individual
# Declaración de IA: escrito con Claude Code (Anthropic) bajo la dirección del
# autor. Cada bloque lleva una nota [IA] con lo que hizo la herramienta y cómo
# se verificó.
#
# Fuentes (iguales en los dos años): posyandu (pos_h, htype 1-3 = arroz de
# calidad alta/media/baja) y tiendas y mercados (bk2_hpj, hpj3type 1 = arroz de
# calidad media). Unidades: 1 = kg, 2 = litro (codebooks cf97pos.pdf,
# ifls2000_cf_POS.cbk, ifls2000_cf_BK2.cbk).
# Salidas: 02_Bases/precios_comunidad.rds; Tablas/precio_*.csv
#------------------------------------------------------------------------------#

source("03_Scripts/utilidades.R")

# [IA] Reportes de 1997: posyandu (comunidad = 4 primeros dígitos de fcode) y
# mercado; solo respuestas válidas en kg o litro | verificado: conteos por
# unidad contra el codebook (pos kg 1.273, litro 406)
p97 <- leer("IFLS2", "Community Data", "pos_h") |>
  filter(htype %in% 1:3, h01x == 1, h01 > 0, h02 %in% 1:2) |>
  transmute(commid = substr(fcode, 1, 4), anio = 1997, fuente = "posyandu",
            calidad = c("alta", "media", "baja")[htype], unidad = c("kg", "litro")[h02], p = h01)
m97 <- leer("IFLS2", "Community Data", "bk2_hpj") |>
  filter(hpj3type == "1", hpj5x == 1, hpj5 > 0) |>
  transmute(commid = commid97, anio = 1997, fuente = "mercado", calidad = "media", unidad = "kg", p = hpj5)

# [IA] Reportes de 2000: posyandu (commid00; 99997+ son códigos) y mercado en
# formato ancho (tres comerciantes) | verificado: kg 1.315 y litro 488 en pos_h
p00 <- leer("IFLS3", "Community Data", "pos_h") |>
  filter(htype %in% c("1", "2", "3"), h01 > 0, h01 < 99997, h02 %in% 1:2) |>
  transmute(commid = as.character(commid00), anio = 2000, fuente = "posyandu",
            calidad = c("alta", "media", "baja")[as.integer(htype)], unidad = c("kg", "litro")[h02], p = h01)
h00 <- leer("IFLS3", "Community Data", "bk2_hpj") |> filter(hpj3type == "1")
m00 <- bind_rows(lapply(list(c("hpj5", "hpj5x"), c("hpj13", "hpj13x"), c("hpj21", "hpj21x")), function(v)
  tibble(commid = as.character(h00$commid00), p = h00[[v[1]]], x = h00[[v[2]]]))) |>
  filter(x == 1, p > 0) |>
  transmute(commid, anio = 2000, fuente = "mercado", calidad = "media", unidad = "kg", p)
rep <- bind_rows(p97, m97, p00, m00)
stopifnot(all(rep$p < 1e90), all(nchar(rep$commid) == 4))
cat("Reportes válidos:\n"); print(with(rep, table(anio, paste(fuente, unidad))))

# [IA] Factor litro→kg: mediana, en las comunidades-año con reportes en las
# dos unidades, de (mediana Rp/litro) / (mediana Rp/kg); un solo factor para
# ambos años | verificado: 0,833 ≈ densidad aparente del arroz (~0,8 kg/l)
fl <- rep |> group_by(commid, anio, unidad) |> summarise(m = median(p), .groups = "drop") |>
  pivot_wider(names_from = unidad, values_from = m) |> filter(!is.na(kg), !is.na(litro))
FACTOR <- median(fl$litro / fl$kg)
cat(sprintf("\nFactor litro/kg = %.4f (n = %d comunidades-año; 1997: %.4f; 2000: %.4f)\n", FACTOR, nrow(fl),
            median(with(fl[fl$anio == 1997, ], litro / kg)), median(with(fl[fl$anio == 2000, ], litro / kg))))
rep <- rep |> mutate(pkg = ifelse(unidad == "litro", p / FACTOR, p))

# [IA] Tres construcciones del precio por comunidad-año, cada una con su
# conjunto de reportes: (i) todos, mediana; (ii) mediana por fuente y promedio
# de las fuentes presentes en AMBOS años; (iii) solo calidad media, mediana |
# verificado: n y medianas impresas abajo
fuente_ok <- rep |> distinct(commid, anio, fuente) |> count(commid, fuente) |> filter(n == 2) |> select(-n)
usados <- list(i_mediana_todos = rep,
               ii_por_fuente_comun = semi_join(rep, fuente_ok, by = c("commid", "fuente")),
               iii_calidad_media = filter(rep, calidad == "media"))
precio_de <- function(cons, d) {
  if (cons == "ii_por_fuente_comun") d <- d |> group_by(commid, anio, fuente) |> summarise(pkg = median(pkg), .groups = "drop")
  d |> group_by(commid, anio) |> summarise(precio = if (cons == "ii_por_fuente_comun") mean(pkg) else median(pkg), .groups = "drop")
}
dosis <- bind_rows(lapply(names(usados), function(k) mutate(precio_de(k, usados[[k]]), cons = k))) |>
  pivot_wider(names_from = anio, values_from = precio, names_prefix = "p") |>
  filter(!is.na(p1997), !is.na(p2000)) |>
  group_by(cons) |> mutate(dosis_cruda = p2000 / p1997 - 1, dosis = wins(dosis_cruda)) |> ungroup()

# [IA] Composición de los reportes USADOS por cada construcción, por comunidad
# y año (número, fuentes, % en litros, % calidad media) y cambios 1997→2000 |
# verificado: (ii) da 0 cambios de fuente y (iii) 0 de calidad, por construcción
resumen <- dosis |> group_by(cons) |> group_modify(function(d, k) {
  cc <- usados[[k$cons]] |> filter(commid %in% d$commid) |> group_by(commid, anio) |>
    summarise(n_rep = n(), fuentes = paste(sort(unique(fuente)), collapse = "+"),
              sh_litro = mean(unidad == "litro"), sh_media = mean(calidad == "media"), .groups = "drop") |>
    pivot_wider(names_from = anio, values_from = c(n_rep, fuentes, sh_litro, sh_media))
  cambio <- with(cc, fuentes_1997 != fuentes_2000 | abs(sh_litro_1997 - sh_litro_2000) > .10 |
                       abs(sh_media_1997 - sh_media_2000) > .10)
  tibble(comunidades = nrow(d), mediana = median(d$dosis_cruda),
         p1 = quantile(d$dosis_cruda, .01), p99 = quantile(d$dosis_cruda, .99), max = max(d$dosis_cruda),
         cambia_n_reportes = sum(cc$n_rep_1997 != cc$n_rep_2000),
         cambia_fuentes = sum(cc$fuentes_1997 != cc$fuentes_2000),
         cambia_sh_litro_10pp = sum(abs(cc$sh_litro_1997 - cc$sh_litro_2000) > .10),
         cambia_sh_calidad_media_10pp = sum(abs(cc$sh_media_1997 - cc$sh_media_2000) > .10),
         cambia_composicion = sum(cambio))
}) |> ungroup()
ver(resumen, "Construcciones del precio (dosis sin winsorizar; cambios de composición 1997→2000 de los reportes usados)")
cor_tab <- dosis |> select(commid, cons, dosis_cruda) |> pivot_wider(names_from = cons, values_from = dosis_cruda)
cm <- cor(cor_tab[, -1], use = "pairwise.complete.obs")
ver(data.frame(cons = rownames(cm), round(cm, 3)), "Correlaciones entre construcciones (pares de comunidades comunes)")
tabla(left_join(resumen, data.frame(cons = rownames(cm), cm), by = "cons"), "precio_construcciones")

# [IA] Criterio escrito (decisiones.md, D1.1): la principal es la construcción
# con menos comunidades cuyo conjunto de reportes usado cambia de composición
# entre 1997 y 2000 (fuentes, o >10 pp en % litros o en % calidad media); a
# igualdad, la que conserva más comunidades | verificado: elección impresa
PRINCIPAL <- resumen$cons[order(resumen$cambia_composicion, -resumen$comunidades)][1]
cat("\nConstrucción principal según el criterio:", PRINCIPAL, "\n")

# [IA] Comparación de reglas de unidades con la construcción principal |
# verificado: solo kg pierde comunidades que venden por litro
kg <- filter(rep, unidad == "kg")
if (PRINCIPAL == "ii_por_fuente_comun")  # con solo kg, las fuentes comunes se recalculan
  kg <- kg |> semi_join(kg |> distinct(commid, anio, fuente) |> count(commid, fuente) |> filter(n == 2), by = c("commid", "fuente"))
if (PRINCIPAL == "iii_calidad_media") kg <- filter(kg, calidad == "media")
solo_kg <- precio_de(PRINCIPAL, kg) |>
  pivot_wider(names_from = anio, values_from = precio, names_prefix = "p") |> filter(!is.na(p1997), !is.na(p2000)) |>
  transmute(commid, dosis_kg_cruda = p2000 / p1997 - 1, dosis_kg = wins(dosis_kg_cruda))
pr <- dosis |> filter(cons == PRINCIPAL)
unid <- tibble(regla = c("solo_kg", "kg_mas_litro"), comunidades = c(nrow(solo_kg), nrow(pr)),
               mediana = c(median(solo_kg$dosis_kg_cruda), median(pr$dosis_cruda)),
               cor_con_principal = c(cor(pr$dosis_cruda[match(solo_kg$commid, pr$commid)], solo_kg$dosis_kg_cruda, use = "complete"), 1))
ver(unid, "Reglas de unidades (construcción principal)"); tabla(unid, "precio_reglas_unidades")

# [IA] Comunidades con precio de 1997 levantado en 1998: libro 2 (mercado) y
# cualquier posyandu de la comunidad | verificado: 27 y 36 (las 27 dentro de las 36)
b2 <- leer("IFLS2", "Community Data", "bk2")
pos <- leer("IFLS2", "Community Data", "pos")
c98_lib2 <- unique(b2$commid97[b2$ivwyr1 %in% 1998])
c98_pos  <- unique(substr(pos$fcode[pos$ivwyr1 %in% 1998], 1, 4))
c98_any  <- union(c98_lib2, c98_pos)
cat(sprintf("\nComunidades con precio de 1997 levantado en 1998: libro 2 = %d; posyandu = %d; cualquiera = %d; libro 2 dentro de cualquiera: %s\n",
            length(c98_lib2), length(c98_pos), length(c98_any), all(c98_lib2 %in% c98_any)))

# [IA] Base comunitaria: dosis principal y de robustez, log del precio de 1997
# y marcas de 1998 | verificado: stopifnot de cortes y unicidad
base <- dosis |> select(commid, cons, p1997, p2000, dosis_cruda, dosis) |>
  pivot_wider(names_from = cons, values_from = c(p1997, p2000, dosis_cruda, dosis)) |>
  rename_with(~ sub(paste0("_", PRINCIPAL), "", .x)) |>
  filter(!is.na(dosis)) |>
  left_join(solo_kg, by = "commid") |>
  # [IA] Número de reportes usados por la construcción principal en cada año (fase 6) | verificado: >= 1 en las comunidades con dosis
  left_join(usados[[PRINCIPAL]] |> count(commid, anio) |> pivot_wider(names_from = anio, values_from = n, names_prefix = "nrep_"), by = "commid") |>
  mutate(ln_p1997 = log(p1997), precio98_lib2 = commid %in% c98_lib2, precio98 = commid %in% c98_any)
q <- quantile(base$dosis_cruda, c(.01, .99))
stopifnot(!anyDuplicated(base$commid), all(base$dosis >= q[1] - 1e-9 & base$dosis <= q[2] + 1e-9))
saveRDS(base, "02_Bases/precios_comunidad.rds")

desc <- base |> summarise(comunidades = n(), p1997_mediana = median(p1997), p2000_mediana = median(p2000),
                          dosis_media = mean(dosis), dosis_de = sd(dosis), dosis_p10 = quantile(dosis, .1),
                          dosis_mediana = median(dosis), dosis_p90 = quantile(dosis, .9),
                          corte_p1 = q[1], corte_p99 = q[2], max_cruda = max(dosis_cruda),
                          r2_provincia = summary(lm(dosis ~ factor(substr(commid, 1, 2))))$r.squared,
                          con_precio98 = sum(precio98), con_precio98_lib2 = sum(precio98_lib2))
ver(desc, "Dosis principal (por comunidad)"); tabla(desc, "precio_dosis_descriptivas")
