# Resultados · Fase 11 (¿arroz o crisis local?, benchmark en escala de β y figura por quintiles)

**Qué se hizo.**
- Decisiones D11.1-D11.5 registradas antes de estimar.
- `03_Scripts/16_otros_bienes.R`: otros bienes, índice, variantes (a)-(c) y benchmark.
- F10 en `13_figuras_finales.R`.
- No cambian la especificación principal ni el preregistro: todo es robustez o descriptivo.
- `00_main.R` corrió desde cero; los 36 csv anteriores quedaron con MD5 idénticos. Log: `07_Log/fase_11.log`.

## Cifras clave

**1. Otros bienes** (`04_Resultados/Tablas/fase11_bienes.csv`; mismas reglas que el arroz):

| Bien | Unidad | Comunidades | Precio mediano 1997 → 2000 (Rp) | Cambio mediano |
|---|---|---:|---|---:|
| Azúcar | kg | 310 | 1.600 → 3.400 | +112,5 % |
| Aceite de cocina | litro | 303 | 2.400 → 3.500 | +43,5 % |
| Kerosene | litro | 308 | 400 → 500 | +29,2 % |

- **Factores de conversión:** aceite 1,000 (213 comunidades-año con kg y litro); azúcar 1,268 (solo 4 comunidades-año, con 11 reportes en litros en 1997).
- **Índice** (promedio de al menos 2 de los 3 bienes): 292 de las 293 comunidades de la muestra (2.456 niños), media 0,673, mediana 0,639. La dosis del arroz en esas comunidades tiene media 0,754.
- **Correlación dosis del arroz-índice:** 0,152 en total y **0,219 dentro de provincia**.

**2. ¿Arroz o crisis local?** (`fase11_regresiones.csv`; columna 4, por +100 %, EE agrupados por comunidad; 2.456 niños, 292 comunidades):

| Especificación | Variable | Coef. | EE | p |
|---|---|---:|---:|---:|
| (4) en la submuestra con índice | arroz | −0,321 | 0,142 | 0,025 |
| (a) (4) + cambio del índice | **arroz** | **−0,317** | 0,144 | 0,029 |
| (a) (4) + cambio del índice | índice | −0,049 | 0,125 | 0,69 |
| (b) precio relativo del arroz (arroz − índice) como dosis | precio relativo | −0,177 | 0,113 | 0,12 |
| (c) cambio del índice como dosis | índice | −0,086 | 0,126 | 0,49 |

**3. Benchmark en la escala de β** (`fase11_benchmark.csv`): HAZ 2000 sobre la dosis, sin controles ni EF: **+0,038** (EE 0,101; p 0,71), 2.472 niños, 293 comunidades.

**4. F10** (`04_Resultados/Figuras/finales/F10_quintiles_dosis.{pdf,png}`; ΔHAZ neto de provincia por quintil de la dosis neta de provincia):

| Quintil | ΔHAZ 1997-2000 | ΔHAZ 1993-1997 (placebo) |
|---|---:|---:|
| Q1 | +0,199 | +0,104 |
| Q2 | +0,016 | +0,244 |
| Q3 | −0,003 | +0,109 |
| Q4 | +0,076 | +0,133 |
| Q5 | −0,141 | +0,091 |

## Qué aporta a la pregunta
- **El efecto del arroz no desaparece** al descontar el alza general de precios de la comunidad: −0,317 con el índice como control, prácticamente igual a la principal.
- El índice de otros bienes no predice el crecimiento ni como control ni como «dosis». La asociación no parece ser una inflación local general: es específica del arroz.
- El precio relativo da un coeficiente menor (−0,177, p 0,12). Esa especificación impone que el índice tenga el mismo efecto con signo opuesto, y (a) no respalda esa restricción.
- **Benchmark:** en niveles de 2000 y sin controles, la asociación es nula (+0,04). La diferencia con −0,32 viene de comparar cambios dentro de provincia en vez de niveles.
- **F10:** en 1997-2000 el crecimiento cae del quintil más bajo al más alto de alza dentro de provincia. En 1993-1997 la relación es plana.

## Supuestos que toca
S3 (exogeneidad frente a otros choques locales): la alternativa de una crisis local general (inflación de todos los bienes) no explica β.

## Abierto
- El índice usa solo tres bienes; el azúcar subió más que el arroz y el kerosene mucho menos.
- La correlación dentro de provincia entre el alza del arroz y el índice es baja (0,22), así que la prueba separa bien los dos cambios.
