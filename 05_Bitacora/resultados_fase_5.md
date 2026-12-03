# Resultados · Fase 5 (figuras de trabajo y reproducibilidad)

**Qué se hizo.** `03_Scripts/09_figuras.R` genera figuras de trabajo (no
finales) en `04_Resultados/Figuras/`, en pdf (`cairo_pdf`) y png:

| Archivo | Contenido |
|---|---|
| `f1_dosis` | Distribución de la dosis (293 comunidades, mediana 0,70) |
| `f2_balance` | Balance estandarizado de 19 características de 1997 sobre la dosis |
| `f3_benchmarks` | Escalera (1)-(4) y panel sin choques provinciales |
| `f4a_placebo` | Placebo, β_post y triple diferencia |
| `f4b_sensibilidad` | Rambachan y Roth, IC por M̄ (quiebre en 0,85) |
| `f5_robustez` | Diez variantes de la columna (4) |
| `f6_heterogeneidad` | β por grupo, seis moderadores preregistrados |
| `haz_corte_60m` | De la fase 1 |

Los IC de las figuras usan ±1,96·EE; las cifras exactas, con la t de `fixest`, están en los csv.

**Reproducibilidad.**
- `00_main.R` se corrió dos veces desde cero; cada vez borra `02_Bases/` y `04_Resultados/`.
- Los **24 csv tienen MD5 idénticos** entre corridas.
- Los logs son idénticos salvo la hora.
- MD5 al final de `07_Log/fase_5.log`; corrida completa en `07_Log/corrida_completa.log`.
- Semilla fija 20261203: `00_main.R` la reinicia antes de cada script.

**Qué queda abierto.**
- El contraste de la línea de pobreza contra el PDF de SMERU solo corre si `SMERU_PDF` apunta al PDF; en las corridas de esta sesión sí apuntaba.
