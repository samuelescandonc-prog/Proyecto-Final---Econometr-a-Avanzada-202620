# Resultados · Fase 4 (robustez y heterogeneidad)

**Qué se hizo.** `03_Scripts/08_robustez.R`, según `plan_fases_3_5.md` y
`preregistro.md`. Log: `07_Log/fase_4.log`.

## Cifras clave

**Robustez de la columna (4)** (`04_Resultados/Tablas/fase4_robustez.csv`; β por +100 %, EE agrupado por comunidad):

| Variante | β | EE | p | n / comunidades |
|---|---:|---:|---:|---|
| Principal (4) | −0,320 | 0,143 | 0,025 | 2.472 / 293 |
| Dosis sin winsorizar | −0,337 | 0,154 | 0,029 | 2.472 / 293 |
| Dosis solo kg | −0,412 | 0,163 | 0,012 | 2.083 / 240 |
| Construcción (i) | −0,322 | 0,149 | 0,032 | 2.472 / 293 |
| Construcción (ii) | −0,381 | 0,153 | 0,013 | 2.472 / 293 |
| Sin \|ΔHAZ\| > 3 | **−0,154** | 0,101 | 0,128 | 2.363 / 293 |
| Pesos `pw00usxa` | −0,481 | 0,172 | 0,006 | 2.472 / 293 |
| HAZ de 1997 como control | **−0,210** | 0,091 | 0,021 | 2.472 / 293 |
| Sin fechas de nacimiento inconsistentes | −0,263 | 0,146 | 0,073 | 2.265 / 292 |
| EE agrupados por kabupaten (143) | −0,320 | 0,164 | 0,052 | 2.472 / 293 |

**Provincia, 13 conglomerados** (`fase4_wild_provincia.csv`):
- EE agrupado por provincia: 0,235, t = −1,36, p (t con 12 gl) = 0,197.
- Wild cluster bootstrap restringido (H0: β = 0; pesos de Webb, 9.999 réplicas, semilla 20261203; programado a mano y verificado contra `feols`): **p = 0,342**.

**Heterogeneidad preregistrada** (`fase4_heterogeneidad.csv`; Holm m = 6): ninguna interacción es distinta de cero; todos los p ajustados = 1.

| Moderador | Interacción | p | β en el grupo con el atributo | β en el resto |
|---|---|---:|---:|---:|
| 0-2 años | −0,185 (0,197) | 0,35 | −0,428 | −0,244 |
| Mujer | +0,180 (0,183) | 0,33 | −0,229 | −0,409 |
| Pobre | +0,163 (0,253) | 0,52 | — | — |
| Urbano | −0,041 (0,240) | 0,86 | — | — |
| Madre con más que primaria | −0,013 (0,246) | 0,96 | — | — |
| Comprador neto | −0,094 (0,195) | 0,63 | — | — |

## Qué aporta a la pregunta
- **El signo es robusto:** negativo en las diez variantes.
- **El tamaño y la significancia no:**
  - Con el HAZ de 1997 como control (que corrige la regresión a la media detectada en el balance), β baja un tercio, a −0,21, y sigue distinto de 0.
  - Sin la cola de \|ΔHAZ\| > 3, baja a −0,15 y deja de ser significativo. Parte de la señal está en cambios extremos, probablemente con error de medición.
  - Con pesos, sube a −0,48.
- **La inferencia depende del nivel de agrupamiento:**
  - Por comunidad y por kabupaten, β es distinto de 0 al 5-10 %.
  - Por provincia (13 conglomerados, wild bootstrap), no lo es (p 0,34). Si los choques relevantes están correlacionados dentro de provincia, la evidencia es débil.
- **Sin heterogeneidad detectable:** con estos EE no se distingue a quién le dolió más.

## Supuestos que toca
- S1/S3: la regresión a la media existe y explica cerca de un tercio de β.
- S4/S3: es coherente con choques o mercados regionales; la inferencia por provincia es la más conservadora.

## Abierto
Hay dos cifras de referencia según el supuesto (ver el acotamiento de la fase 6):
- la principal preespecificada, −0,320;
- o la versión con control por HAZ de 1997, −0,210, que corrige el desbalance detectado.
