# Resultados · Fase 6 (diagnósticos adicionales)

**Qué se hizo.**
- `03_Scripts/10_diagnosticos.R`, según `plan_fases_3_5.md` (sección de la fase 6).
- El único cambio a un script anterior: `02_precios.R` guarda `nrep_1997` y `nrep_2000`, y `05_muestra.R` los pasa a la base. Los 24 csv de las fases 1-5 quedaron con MD5 idénticos.
- No se tocaron la especificación principal ni el preregistro.
- `00_main.R` se corrió desde cero. Log: `07_Log/fase_6.log`.

## Cifras clave

**1. Bracketing** (`fase6_bracketing.csv`):

| Modelo | β | IC 95 % |
|---|---:|---|
| DiD / efectos fijos | −0,320 | [−0,601; −0,040] |
| Dependencia del rezago | −0,210 | [−0,389; −0,031] |

El efecto queda acotado entre −0,21 y −0,32 HAZ por +100 %. La unión de los IC es [−0,601; −0,031].

**2. Desbalance del HAZ inicial** (`fase6_balance_haz.csv`; sobre la dosis con EF de provincia):

| HAZ y grupo | Coef. | EE | p | n |
|---|---:|---:|---:|---:|
| 1997, toda la muestra | +0,323 | 0,144 | 0,026 | 2.472 |
| 1997, < 24 meses | **+0,755** | 0,314 | 0,017 | 687 |
| 1997, ≥ 24 meses | +0,152 | 0,134 | 0,26 | 1.785 |
| Diferencia por edad | +0,554 | 0,317 | 0,082 | — |
| 1997, acostados | +0,633 | 0,319 | 0,048 | 722 |
| 1997, de pie | +0,209 | 0,139 | 0,13 | 1.750 |
| Diferencia por método | +0,315 | 0,328 | 0,34 | — |
| Placebo, HAZ 1993 (todos) | −0,124 | 0,154 | 0,42 | 2.296 |
| Placebo, HAZ 1993 (sin los 684) | **−0,302** | 0,156 | 0,055 | 1.612 |
| Placebo, HAZ 1997 (sin los 684) | −0,321 | 0,122 | 0,009 | 1.612 |

- 652 de los 687 menores de 24 meses se midieron acostados.
- **Lectura:** las comunidades de mayor alza no tenían niños más altos en 1993; si acaso, más bajos. La ventaja de 1997 se concentra en los bebés medidos acostados, donde el error de medición es mayor. Es coherente con una ventaja transitoria (ruido) que revierte, que es justo el caso en que el DiD exagera y el control por rezago corrige.

**Controles que fallan en el balance** (`fase6_balance_fallan.csv`; estandarizado = DE de la variable por 1 DE de dosis, DE de la dosis = 0,309):

| Variable | Coef. | Estandarizado | p | Nota |
|---|---:|---:|---:|---|
| ln P1997 | −0,631 | −0,56 | < 0,001 | Reversión del precio; ya es control |
| Agua por tubería en la comunidad | +0,272 | +0,17 | 0,008 | |
| HAZ de 1997 | +0,323 | +0,07 | 0,026 | |
| Urbano | +0,225 | +0,14 | 0,035 | |
| Productor de arroz | +0,058 | +0,04 | 0,090 | Solo al 10 % |

Las tres primeras de la lista sin ln P1997 (agua por tubería, HAZ de 1997, urbano) entran en la prueba conjunta de la fase 3 (F = 1,97, p = 0,013); los desbalances son pequeños en DE.

**3. Kabupaten** (`fase6_kabupaten.csv`):
- Varianza de la dosis entre las 293 comunidades: **12,4 % entre provincias, 54,4 % entre kabupaten dentro de provincia, 33,1 % dentro de kabupaten**.
- Hay 143 kabupaten. 73 tienen ≥ 2 comunidades (223 comunidades); 72 de esos tienen dosis distinta. 70 comunidades están solas en su kabupaten.
- EE de β: 0,143 con EF de provincia y 0,302 con EF de kabupaten.
- MDE (80 %, 5 %): 0,40 con EF de provincia; **0,85 con EF de kabupaten (2,6 × |β|)**.
- **Conclusión:** la prueba con EF de kabupaten **no tiene potencia**. Su β de −0,076 no permite distinguir entre «no hay efecto dentro de kabupaten» y un efecto de −0,32. No es evidencia en contra, pero tampoco a favor.

**4. Vecinas y error de medición** (`fase6_reportes_vecinas.csv`):
- **Vecinas:** comunidades de la muestra con el mismo kabupaten modal de sus hogares, sin la propia. La dosis de las vecinas es el promedio simple de sus dosis winsorizadas.
- 223 comunidades tienen al menos una vecina: media 2,91 vecinas, mediana 2, máximo 9.
- **Reportes de precio por comunidad-año** (construcción principal: calidad media, posyandu + tiendas y mercados):

| Año | Media | Mediana | Rango | Con 1 reporte | Con 2 | Con 3 o más |
|---|---:|---:|---|---:|---:|---:|
| 1997 | 4,00 | 4 | 1-7 | 3,8 % | 12,3 % | 84,0 % |
| 2000 | 4,27 | 5 | 1-7 | 2,0 % | 15,4 % | 82,6 % |

- Con ~4 reportes por año, la dosis de cada comunidad es una razón de dos medianas de pocos datos. El error de medición puede atenuar el coeficiente de la dosis propia y trasladar señal a un promedio de vecinas (que promedia ~12 reportes por año). No se estima IV.

## Qué aporta a la pregunta
- El efecto queda acotado entre −0,21 y −0,32 HAZ por +100 % de alza. El HAZ de 1997 no muestra una ventaja estructural de las comunidades de mayor alza (1993 va en sentido contrario), lo que favorece la cota de −0,21 como la más prudente.
- Las dos alertas de la fase 3 se reclasifican:
  - **kabupaten:** «no informativo» (sin potencia), no «en contra»;
  - **vecinas:** evidencia en contra de un SUTVA estricto a nivel de comunidad, pero no se separa del error de medición del precio propio.

## Supuestos que toca
Veredictos actualizados en `supuestos.md` (tabla de resumen y bracketing).

## Abierto
- Las dos cotas (−0,320 y −0,210) corresponden a supuestos distintos; los datos no permiten elegir entre ellos.
- Separar derrames de error de medición requeriría IV o más reportes; no se hace, por instrucción.
