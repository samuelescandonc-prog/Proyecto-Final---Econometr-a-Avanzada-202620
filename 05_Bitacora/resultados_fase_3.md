# Resultados · Fase 3 (supuestos y comprobaciones)

**Qué se hizo.** `03_Scripts/07_supuestos.R`, según `plan_fases_3_5.md`. Log:
`07_Log/fase_3.log`. Tablas: `04_Resultados/Tablas/fase3_*.csv`. Todo con la
especificación (4) y EE agrupados por comunidad, salvo que se diga otra cosa.

## Cifras clave

**1. Placebo y triple diferencia** (`fase3_triple.csv`): EF de provincia × periodo, controles comparables (edad al inicio, sexo, ln P1997 por periodo).

| Variante | β_pre (placebo) | β_post | Triple diferencia | n pre / post |
|---|---|---|---|---|
| Principal (placebo sin los 684) | −0,011 (0,127; p 0,93) | −0,324 (0,141; p 0,022) | −0,313 (0,173; p 0,071) | 1.612 / 2.472 |
| Con los 684 | −0,085 (0,140) | −0,324 (0,141) | −0,239 (0,198; p 0,23) | 2.296 / 2.472 |
| Dosis de la comunidad de 1993 | −0,018 (0,127) | −0,324 (0,141) | −0,306 (0,173; p 0,078) | 1.606 / 2.472 |

El placebo solo, con EF de provincia, da −0,011 (EE 0,127).

**2. Rambachan y Roth, magnitudes relativas** (`fase3_honestdid.csv`; `HonestDiD` 0.2.8 corre con un periodo previo, IC C-LF):
- IC 95 % de β_post con M̄ = 0: [−0,602; −0,042]. Con M̄ = 0,5: [−0,630; −0,025].
- **M̄ de quiebre = 0,85** (grilla de 0,05). El IC deja de excluir el 0 si la violación de tendencias posterior puede ser ≥ 0,85 veces la máxima previa.
- Como b_1993 es casi 0 pero impreciso (EE 0,127), el método usa la incertidumbre de la tendencia previa.

**3. Balance** (`fase3_balance.csv`; característica de 1997 sobre la dosis, EF de provincia):
- Desbalanceadas:
  - **HAZ de 1997: +0,323 (EE 0,144; p 0,026).**
  - Urbano: +0,225 (p 0,035).
  - Agua por tubería en la comunidad: +0,272 (p 0,008).
  - ln P1997: −0,631 (p < 0,001; reversión a la media del precio, que la especificación ya controla).
- Prueba conjunta (17 características): **F = 1,97, p = 0,013**.
- Sin desbalance: edad, sexo, pobreza, gasto, educación de la madre, comprador neto, sequía/incendio de 1997.

**4. Desgaste** (`fase3_desgaste.csv`; Pr por +100 %, entre los 3.162 con dosis):

| Paso | Sin EF | Con EF de provincia |
|---|---|---|
| Llegar a la muestra final | −0,086 (p 0,021) | −0,033 (p 0,31) |
| Talla y edad en 1997 | −0,094 (p 0,007) | −0,044 (p 0,16) |
| HAZ válido 1997, talla y edad 2000, HAZ válido 2000 | \|coef\| ≤ 0,007 | (≤ 0,007) |

El desgaste entre 1997 y 2000 no depende de la dosis. La menor cobertura de 1997 en comunidades de mayor alza es entre provincias y anterior al alza.

**5. Anticipación** (`fase3_anticipacion.csv`):

| Muestra | β | EE | Niños | Comunidades |
|---|---:|---:|---:|---:|
| Completa | −0,320 | 0,143 | 2.472 | 293 |
| Principal: sin precio de 1998 ni niños medidos en 1998 | −0,384 | 0,164 | 2.225 | 258 |
| Sin libro 2 de 1998 | −0,402 | 0,156 | 2.278 | 269 |
| Sin las 96 comunidades con algún hogar en 1998 | −0,393 | 0,192 | 1.795 | 204 |

En la última variante se pierden 677 niños (27 %) y 89 comunidades.

**6. Linealidad** (`fase3_linealidad.csv`; terciles dentro de provincia):

| Contraste | Coeficiente | Implicado por β lineal |
|---|---|---:|
| T2 − T1 | +0,008 (0,065) | −0,085 |
| T3 − T1 | −0,087 (0,082) | −0,195 |

La forma es plana hasta el tercil medio y negativa en el alto, de menor tamaño que lo lineal. Es muy imprecisa.

**7. Choques simultáneos** (`fase3_choques.csv`):
- \+ sequía o incendio de 1997: −0,318 (0,140). Por separado: −0,322 (0,139). β no cambia.
- **EF de kabupaten en lugar de provincia: −0,076 (EE 0,302; p 0,80).** Solo identifican 223 comunidades en 73 kabupaten con ≥ 2 comunidades; 70 comunidades quedan solas en su kabupaten.

**8. Derrames** (`fase3_sutva.csv`; 1.804 niños y 223 comunidades con vecinas en su kabupaten):
- β en esa submuestra: −0,250 (0,215).
- Con la dosis media de las vecinas: **propia −0,031 (0,236), vecinas −0,448 (0,211; p 0,035)**.
- Mudanza fuera de la comunidad de 1997 (8,9 % de los niños): +0,042 por +100 % (p 0,17).

## Qué aporta a la pregunta
- La asociación negativa no se explica por:
  - una tendencia previa (placebo ≈ 0);
  - la sequía o los incendios de 1997;
  - el desgaste posterior a 1997;
  - las mediciones de 1998.
- Pero hay tres alertas:
  - (a) Los niños de comunidades de mayor alza tenían mejor HAZ en 1997. Con un HAZ de 1997 ruidoso, la regresión a la media empuja β hacia valores negativos. Se prueba en la fase 4 con el HAZ de 1997 como control.
  - (b) Dentro de kabupaten, la señal desaparece. La dosis de las vecinas predice mejor que la propia. La variación que identifica β parece ser del mercado regional (kabupaten), no de la comunidad. Eso debilita la exogeneidad a nivel de comunidad y SUTVA. Una lectura alternativa: el precio comunitario mide con error un precio regional.
  - (c) La forma no es claramente lineal.

## Supuestos que toca
S1-S6 (veredictos en `supuestos.md`).

## Abierto
- Robustez con el HAZ de 1997 como control y el resto de la fase 4.
- La triple diferencia no es significativa al 5 % (p 0,071).
