# Resultados · Fase 7 (segunda pregunta: exposición del hogar al arroz comprado)

**Qué se hizo.**
- Antes de estimar: adición al preregistro del 1-dic-2026 (con la aclaración de que se escribió después de ver las seis interacciones del 30-nov), D7.1-D7.4 y el plan en `plan_fases_3_5.md`.
- Scripts nuevos:
  - `11_exposicion.R`: E1, E2 y comprador neto; E1 de 1993 para el placebo.
  - `12_interaccion_exposicion.R`: (a)-(c), grupos, magnitud, placebo, robustez y balance.
  - `13_figuras_finales.R`: F1-F9 en `04_Resultados/Figuras/finales/`.
- No cambiaron la base, la dosis ni la especificación (4). Los MD5 de los 29 csv de las fases 1-6 son idénticos antes y después.
- Log: `07_Log/fase_7.log`.

## Cifras clave

**1. Exposición E1** (`fase7_exposicion_descriptivas.csv`; 2.470 de 2.472 niños, 2 sin gasto válido):
- Distribución: media 0,111 (DE 0,116); p10 0, p25 0, mediana 0,088, p75 0,172, p90 0,266.
- **29,1 % con E1 = 0.** Comprador neto: 70,1 %. E2 > 0: 19,7 %.
- Ningún valor imposible (E1 > 1: 0). El máximo, 0,808, no supera 2 × p99 (0,478): **sin winsorización** (regla D7.2).
- Correlación de E1 con:

  | Variable | Correlación |
  |---|---:|
  | Pobre | +0,26 |
  | Urbano | −0,14 |
  | ln gasto per cápita | −0,34 |
  | Productor de arroz | −0,39 |
  | E2 | −0,33 |
  | Comprador neto | +0,62 |

- **69,1 % de la varianza de E1 está dentro de las comunidades**: hay base para (c).
- **1993** (`fase7_exposicion_1993.csv`): 31 hogares compraron el arroz junto con otros alimentos y quedan con E1 = NA. Placebo sin los 684: 1.602 de 1.612 niños con E1 de 1993 (media 0,117, 31,2 % en cero). Pobres en 1993: 33,6 %.
- **No existe medida de productor neto** en 1997 (D7.3). Se usó comprador neto, una aproximación basada en el consumo.

**2. Interacción dosis × E1** (por +100 % de alza y +10 pp de E1; `fase7_interaccion.csv`):

| Especificación | Coef. | EE | p | n / comunidades |
|---|---:|---:|---:|---|
| (a) (4) + dosis × E1 | −0,032 | 0,074 | 0,67 | 2.470 / 293 |
| (b) + dosis × pobre, urbano, ln gasto | −0,053 | 0,072 | 0,46 | 2.470 / 293 |
| **(c) EF de comunidad [prueba principal]** | **−0,111** | **0,069** | **0,109** | 2.460 / 283 |
| Comprador neto en lugar de E1, (c) | −0,248 | 0,218 | 0,26 | — |

En (c), 10 niños de comunidades con un solo niño salen por ser *singletons*.

**3. Magnitud** (`fase7_magnitud.csv`; E1: p25 = 0, p75 = 0,172; 1 DE OMS = 5,04 cm):

| Medida | HAZ | EE | cm |
|---|---:|---:|---:|
| (b) +100 % de alza, E1 en p25 | −0,256 | 0,157 | −1,29 |
| (b) +100 % de alza, E1 en p75 | −0,347 | 0,160 | −1,75 |
| (b) brecha p75 − p25 | −0,091 | 0,123 | −0,46 |
| (c) brecha p75 − p25, dentro de comunidad | −0,191 | 0,119 | −0,96 |
| (c) nivel en p25 (nivel de (b) + gradiente de (c)) | −0,192 | — | −0,97 |
| (c) nivel en p75 (ídem) | −0,383 | — | −1,93 |

Los niveles de (c) combinan dos modelos, así que no tienen EE.

**4. Efecto de la dosis por grupo** (columna 4 en cada grupo; `fase7_grupos.csv`):

| Grupo | Efecto | EE | n |
|---|---:|---:|---:|
| E1 = 0 | −0,331 | 0,217 | 719 |
| Tercil bajo (0-10 %) | −0,582 | 0,263 | 584 |
| Tercil medio (10-18 %) | −0,323 | 0,250 | 584 |
| Tercil alto (18-81 %) | −0,282 | 0,332 | 583 |
| Comprador neto | −0,286 | 0,177 | 1.731 |
| No comprador neto | −0,341 | 0,210 | 739 |

No aparece un gradiente monótono.

**5. S7** (`fase7_interaccion.csv`, `fase7_balance.csv`):
- **Placebo 1993→1997:** análogo de (c) +0,173 (EE 0,118; p 0,14), **MDE 0,33**; análogo de (b) +0,140 (0,085; p 0,10).
- **(c) + HAZ de 1997: −0,035** (0,060; p 0,56). (c) sin |ΔHAZ| > 3: −0,113 (0,061; p 0,062).
- **Balance dentro de comunidad:** E1 predice un HAZ de 1997 más bajo, −0,105 por +10 pp (p < 0,001). Dosis × E1 no lo predice: +0,106 (p 0,25).

## Qué aporta a la pregunta
- **Segunda parte de la pregunta:**
  - Las estimaciones puntuales apuntan a más daño en los hogares que gastaban más en arroz comprado: −0,11 HAZ por +10 pp de exposición en (c), una brecha p75 − p25 de ≈ −1 cm.
  - **La prueba principal no es significativa** (p = 0,109). El gradiente se reduce en dos tercios al controlar por el HAZ de 1997, y el placebo, sin potencia, tiene el signo opuesto.
  - Con estos datos **no se puede afirmar** que el daño sea mayor en los hogares más dependientes del arroz comprado. Tampoco se puede descartar un gradiente del tamaño estimado.
- **Primera parte**, sin cambios: −0,21 a −0,32 HAZ por +100 % de alza (fases 2-6).

## Supuestos que toca
S7 (nuevo): no informativo, con señales en contra (`supuestos.md`).

## Figuras finales
`04_Resultados/Figuras/finales/F1`-`F9` (pdf con `cairo_pdf` y png a 300 dpi, 6,5 × 4 pulgadas).
- IC 95 % = ± t(G − 1) · EE agrupado por comunidad. En F6, las filas por distrito y por provincia usan su propio G.
- Las figuras de trabajo de la fase 5 (`09_figuras.R`) siguen con ±1,96 · EE.

## Abierto
- La prueba principal de la segunda pregunta no rechaza. Los datos solo permiten decir que es imprecisa, no que el efecto sea nulo.
- La educación «otra» de 1993 (`ks11a1`) se trató como anual (÷ 12); la etiqueta no dice la periodicidad (D7.4).
