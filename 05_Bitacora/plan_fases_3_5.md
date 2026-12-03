# Plan de la fase 6 (diagnósticos adicionales; agregado el 30-nov-2026, antes de implementarla)

No cambia la especificación principal ni el preregistro. Script nuevo:
`03_Scripts/10_diagnosticos.R`. Único cambio a uno existente: `02_precios.R`
guarda el número de reportes usados por comunidad-año (`nrep_1997`,
`nrep_2000`), sin tocar la dosis.

1. **Bracketing (Angrist y Pischke, cap. 5):** la columna (4) (DiD, efectos fijos) y la (4) + HAZ de 1997 (dependencia del rezago), con IC 95 %, en `fase6_bracketing.csv`.
2. **HAZ de 1997:**
   - balance sobre la dosis (EF de provincia) por edad (< 24 frente a ≥ 24 meses) y por método (acostado frente a de pie), con prueba de diferencia por interacción;
   - balance del HAZ de 1993 en la cohorte placebo (con y sin los 684);
   - lista de las características que fallan en el balance, con su magnitud estandarizada.
3. **Kabupaten:**
   - descomposición de la varianza de la dosis entre comunidades (entre provincias / entre kabupaten dentro de provincia / dentro de kabupaten);
   - kabupaten con ≥ 2 comunidades y con dosis distinta;
   - efecto mínimo detectable con EF de kabupaten (80 % de potencia, 5 %): MDE ≈ 2,80 × EE.
4. **Vecinas y error de medición:**
   - definición de las vecinas;
   - número de vecinas por comunidad;
   - reportes de precio por comunidad-año (media, mediana, distribución), por año.
5. **`supuestos.md`:** veredictos que distinguen «debilitado» (la evidencia va en contra) de «no informativo» (la prueba no tiene potencia).
6. **Cierre:** `00_main.R` desde cero, `07_Log/fase_6.log` y `resultados_fase_6.md`.

# Plan de las fases 3-5 (escrito antes de implementarlas, 30-nov-2026)

Todas usan la especificación (4) y los EE agrupados por comunidad, salvo que
se diga otra cosa.

## Fase 3 · `03_Scripts/07_supuestos.R`
1. **Triple diferencia (S1).**
   - Se apilan las dos cohortes. «Post» = ΔHAZ 1997→2000 de la muestra principal (2.472). «Pre» = ΔHAZ 1993→1997 de la placebo, sin los 684 que están en las dos cohortes (D1.15).
   - Dosis = la de la comunidad de 1997 en las dos.
   - Modelo: `dhaz ~ dosis:pre + dosis:post + ln_p1997:periodo + edad_base:periodo + mujer:periodo | prov^periodo`. Controles comparables: edad en meses al inicio y sexo, los únicos medidos igual en 1993 y 1997.
   - Se reportan β_pre (placebo), β_post y β_post − β_pre (triple diferencia), con el EE de la combinación lineal.
   - Robustez: incluir los 684; dosis de la comunidad de 1993.
   - También el placebo solo, con controles y EF de provincia.
2. **Rambachan y Roth (2023), magnitudes relativas.**
   - Estudio de eventos con 1997 como referencia: b_1993 = −β_pre, b_2000 = β_post, con su vcov del modelo apilado.
   - Se prueba `HonestDiD::createSensitivityResults_relativeMagnitudes` con un periodo previo, M̄ de 0 a 2.
   - Si no corre con un periodo previo: a mano, |δ_post| ≤ M̄·|δ_pre|, IC = [β_post − M̄·|b_1993| − 1,96·EE; β_post + M̄·|b_1993| + 1,96·EE]. Es conservador porque trata b_1993 como fijo; se documenta.
   - Se reporta el M̄ de quiebre (el primero en que el IC incluye 0).
3. **Balance (S3, regresión a la media).**
   - Cada X de 1997, el HAZ de 1997, la sequía/incendio de 1997 y el ln P1997 sobre la dosis, con EF de provincia, agrupado por comunidad.
   - F conjunta: la dosis sobre todas las X con EF de provincia, Wald de que todas son 0.
4. **Desgaste (S5).**
   - Entre los 3.162 niños con comunidad con dosis: Pr(en la muestra final) sobre la dosis, con y sin EF de provincia.
   - Descomposición por paso condicional: 4|3, 5|4, 6|5, 7|6.
5. **Anticipación (S2).**
   - Principal: (4) sin las comunidades con precio de 1997 levantado en 1998 y sin los niños medidos en 1998.
   - Variantes: solo libro 2 (+ niños de 1998); sin las comunidades con algún hogar en 1998 (+ niños de 1998).
6. **Linealidad (S6).** Terciles de la dosis dentro de provincia (cortados entre comunidades), T2 y T3 frente a T1 en la especificación (4), comparados con lo que implica el β lineal: β × (dosis media del tercil − dosis media de T1).
7. **Choques simultáneos (S3).** (4) + sequía/incendio de 1997; (4) con EF de kabupaten en lugar de provincia; reportar n de kabupaten.
8. **SUTVA (S4), barato.**
   - (4) + la dosis media de las otras comunidades del mismo kabupaten (deja fuera la propia).
   - Probabilidad de que el niño viva en 2000 fuera de su comunidad de 1997, según la dosis.

## Fase 4 · `03_Scripts/08_robustez.R`
- **Robustez de (4), un cambio a la vez:**
  - dosis sin winsorizar; solo kg; construcciones (i) y (ii);
  - sin |ΔHAZ| > 3;
  - pesos `pw00usxa`;
  - HAZ de 1997 como control;
  - sin fechas de nacimiento inconsistentes.
- **Agrupamiento alternativo:** kabupaten (si hay ≥ 30). Provincia (13 conglomerados) con wild cluster bootstrap restringido (WCR, pesos de Webb, 9.999 réplicas, semilla fija), escrito a mano porque `fwildclusterboot` no está en CRAN.
- **Heterogeneidad:** exactamente lo de `preregistro.md` (6 interacciones, Holm m = 6).

## Fase 5 · `03_Scripts/09_figuras.R`
- Figuras de trabajo (pdf y png):
  - distribución de la dosis;
  - balance (coeficientes);
  - benchmarks frente a la escalera;
  - placebo, triple diferencia y sensibilidad (β_post e IC por M̄);
  - robustez (coeficientes);
  - heterogeneidad.
- Las tablas ya están en csv.
- Al final, `00_main.R` corre dos veces desde cero y se comparan los MD5 de todos los csv.

# Plan de la fase 7 (escrito el 1-dic-2026, antes de implementarla)

No cambian la base, la dosis, la especificación (4) ni el preregistro del 30-nov. La adición al preregistro y D7.1-D7.4 se escriben antes de estimar.

1. **`03_Scripts/11_exposicion.R`**
   - **1997:** E1, E2 y comprador neto, con NA (participación > 1, gasto ≤ 0) y winsorización condicional.
   - **Descriptivas:** media, p10, p25, p50, p75, p90, % con E1 = 0, y correlaciones con pobre, urbano, ln gpc y productor.
   - **Varianza:** % de la de E1 dentro de comunidad (1 − R² de E1 sobre EF de comunidad, entre los niños de la muestra).
   - **1993:** E1 con `buk1ks1` (D7.4), gasto, pobre (línea de 1993), urbano y ln gpc de 1993 para la cohorte placebo. Contraste de tres líneas de 1993 contra el PDF si `SMERU_PDF` existe.
   - **Salidas:** `02_Bases/exposicion.rds`; `fase7_exposicion_*.csv`.
2. **`03_Scripts/12_interaccion_exposicion.R`**
   - (a), (b), (c) y n.
   - Columna (4) por grupos de E1 y por comprador neto.
   - Magnitud en p25 y p75. Con (b): efecto de +100 % con los demás moderadores en su media. Con (c): la brecha p75 − p25 identificada dentro de comunidad, y el nivel combinando la β de (b) con el gradiente de (c), señalado como tal. Conversión a cm con la DE OMS media de la fase 2.
   - Placebo de la interacción, (c) + HAZ de 1997, (c) sin |ΔHAZ| > 3 y balance de E1 sobre el HAZ de 1997 dentro de comunidad.
   - **Salidas:** `fase7_*.csv`.
3. **`supuestos.md`:** S7 con prueba y veredicto.
4. **`03_Scripts/13_figuras_finales.R`**
   - F1-F9 en `04_Resultados/Figuras/finales/`: 6,5 × 4 pulgadas, `cairo_pdf` y png a 300 dpi.
   - Etiquetas en palabras, IC 95 % = ±t(G−1)·EE agrupado por comunidad y una nota con n.
5. **Cierre:** `00_main.R` desde cero, MD5 de los csv de las fases 1-6 sin cambios, `07_Log/fase_7.log` y `resultados_fase_7.md`.
