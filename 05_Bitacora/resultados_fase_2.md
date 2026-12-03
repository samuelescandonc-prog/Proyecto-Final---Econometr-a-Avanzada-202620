# Resultados · Fase 2 (estimación principal, equivalencia y benchmarks)

**Qué se hizo.**
- Se escribió `preregistro.md` antes de estimar.
- `03_Scripts/06_principal.R` estima la escalera (1)-(4) en diferencias, comprueba la equivalencia con el panel (EF de niño y de provincia × año), calcula la magnitud y corre los benchmarks.
- Log: `07_Log/fase_2.log`.

## Cifras clave
Todas con 2.472 niños, 293 comunidades y EE agrupados por comunidad (`04_Resultados/Tablas/fase2_escalera.csv`).

| Especificación | β (HAZ por +100 %) | EE | IC 95 % | p |
|---|---:|---:|---|---:|
| (1) solo dosis | −0,252 | 0,119 | [−0,487; −0,017] | 0,035 |
| (2) + controles de 1997 | −0,246 | 0,118 | [−0,478; −0,013] | 0,038 |
| (3) + EF de provincia | −0,321 | 0,116 | [−0,550; −0,093] | 0,006 |
| **(4) + ln P1997 (principal)** | **−0,320** | **0,143** | [−0,601; −0,040] | **0,025** |

- **Choques provinciales.** Al agregar EF de provincia, β pasa de −0,246 a −0,321 (−0,076). Las provincias de más alza no son las de peor crecimiento; dentro de provincia, la asociación es más negativa.
- **Magnitud** (aproximación: β × DE media de la talla de referencia OMS a la edad y el sexo de cada niño en 2000 = 5,04 cm, M·S de las tablas LMS de `anthro`/`anthroplus`):

| Medida | HAZ | cm |
|---|---:|---:|
| β, por +100 % de alza | −0,320 | −1,61 |
| Dosis mediana (+66,7 % entre niños) | −0,214 | −1,08 |
| Diferencia p90 − p10 de la dosis (1,20 − 0,40) | −0,256 | −1,29 |

  - β equivale a 0,24 DE del ΔHAZ.
  - Equivale a un 18 % del déficit medio de HAZ de 1997 (−1,77).
- **Equivalencia** (`fase2_equivalencia.csv`):
  - β en diferencias = β en panel (|dif| = 3e-15).
  - Con la misma corrección, `ssc(K.adj = FALSE)`, los EE son idénticos: 0,1416 en las dos formas.
  - Con la corrección por defecto difieren poco (0,1425 frente a 0,1422) porque (n−1)/(n−K) cuenta n y K distintos.
- **Benchmarks** (`fase2_benchmarks.csv`):

| Benchmark | Estimación | EE | p | Muestra |
|---|---:|---:|---:|---|
| (a) Diferencia ingenua del HAZ de 2000, tercio alto − bajo de dosis | +0,046 | 0,084 | 0,59 | 1.608 niños, 195 comunidades |
| (a) escalado por la diferencia de dosis entre tercios (0,688) | +0,066 | — | — | — |
| (b) Panel con EF de niño y de año, sin provincia × año | −0,220 | 0,133 | 0,100 | — |

  - (a) es positivo: compara niveles de 2000 y no descuenta que los niños de comunidades de mayor alza ya diferían en 1997.
  - (b) es la columna (2) más ln P1997, sin EF de provincia: el diseño típico de la literatura.
- **Diagnóstico de la dosis** (no cambia la principal): la columna (4) da β = −0,322 (EE 0,149) con la construcción (i) y −0,381 (EE 0,153) con la (ii).

**Frente a la referencia de −0,3 (EE ~0,14):** β = −0,320 con EE 0,143. Coincide; no hay diferencia que explicar.

**Nota técnica.** Los indicadores de faltante de pobre, comprador neto y productor de arroz salen por colinealidad: marcan los mismos 2 niños que `falta_ln_gpc`. No afecta a β.

## Qué aporta a la pregunta
- Un alza de +100 % en el precio del arroz de la comunidad se asocia con −0,32 DE de crecimiento en talla para la edad entre 1997 y 2000 (≈ −1,6 cm). Es un efecto causal bajo tendencias paralelas condicionales (fuertes) y linealidad.
- Descontar los choques provinciales hace β más negativo (de −0,22/−0,25 a −0,32).
- La comparación ingenua ni siquiera tiene el signo correcto.

## Supuestos que toca
- S1: la sensibilidad de β a los EF de provincia indica que la variación entre provincias confunde. Con la provincia absorbida, el supuesto se vuelve intraprovincial.
- S6: la lectura de +100 % frente a 0 extrapola.

## Abierto
- Placebo y triple diferencia, Rambachan-Roth, balance (incluido el HAZ de 1997), desgaste, anticipación, linealidad y choques simultáneos (fase 3).
- Agregar ln P1997 sube el EE de 0,116 a 0,143: el precio inicial y la dosis están correlacionados (reversión a la media del precio).
