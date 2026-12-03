# Preregistro de la heterogeneidad (fijado el 30-nov-2026, ANTES de estimar cualquier β)

Escrito antes de correr la fase 2: no se había estimado ningún coeficiente de
la dosis cuando se fijó esta lista. No se agregan, quitan ni redefinen
grupos después de ver resultados. Cualquier análisis adicional se reporta
como exploratorio.

## Especificación base
La principal (columna 4 de la fase 2), en diferencias:

ΔHAZ_icp = β·Dosis_c + γ·ln P_c,1997 + X'_ic,1997·δ + μ_p + ε_icp

- Muestra: `02_Bases/base_principal.rds` (2.472 niños, 293 comunidades).
- EE agrupados por comunidad (`commid97`).

## Grupos (todos medidos en 1997, en la base con NA originales `_mod`)

| # | Moderador G | Definición | Variable |
|---|---|---|---|
| H1 | Edad | 0-2 años en 1997 (edad < 36 meses) frente a 3-5 | `edad_m97 < 36` |
| H2 | Sexo | Mujer | `mujer` |
| H3 | Pobre | Gasto per cápita de 1997 bajo la línea oficial de dic-1997 de su provincia y zona (Widyanti et al. 2009) | `pobre_mod` |
| H4 | Urbano | Hogar urbano en 1997 | `urbano_mod` |
| H5 | Educación de la madre | Madre en el hogar con más que primaria | `madre_mas_primaria_mod` |
| H6 | Comprador neto de arroz | Compra de arroz de la última semana > producción propia consumida | `comprador_neto_mod` |

## Regla de estimación
- Para cada G, por separado: la especificación base más G y Dosis × G. Si G ya está en X, entra una sola vez.
- Parámetro de interés: el coeficiente de Dosis × G (diferencia de β entre grupos).
- También se reporta β en cada grupo (β y β + interacción, con su EE).
- Niños con G faltante: salen solo de esa regresión. Se reporta n por modelo.

## Inferencia de las seis interacciones (30-nov)
- Holm-Bonferroni sobre los 6 p de las interacciones (m = 6, α = 0,05, bilateral). Se reportan el p sin ajustar y el ajustado.
- Lectura: una interacción es «distinta de cero» solo si su p ajustado < 0,05. Las demás se describen como sin evidencia de heterogeneidad, no como efectos iguales.
- Nada de aprendizaje automático. No se buscan cortes óptimos.

## Adición del 1-dic-2026 (tras la reunión con el profesor)

**Honestidad sobre el momento.** Esta sección se escribió el 1-dic-2026, **después** de ver los resultados de las seis interacciones preregistradas el 30-nov (fase 4: ninguna distinta de cero tras Holm; `04_Resultados/Tablas/fase4_heterogeneidad.csv`) y **antes** de cualquier estimación con la exposición del hogar. Es el análisis principal de la segunda pregunta del trabajo; las seis interacciones del 30-nov pasan a ser robustez.

**Nueva pregunta.** «Cuando el precio del alimento básico de un país se dispara, ¿cuánto crecimiento pierden los niños pequeños, y es mayor el daño en los hogares que dependían más del arroz que compraban?» La primera parte la responden las fases 2-6. Esta adición fija cómo se responde la segunda.

**Exposición del hogar (medida en 1997, antes del alza).**
- **E1 (principal):** participación del arroz comprado en el gasto mensual total del hogar = valor semanal del arroz comprado × 30/7 / gasto mensual total (agregado D1.12).
- **E2:** participación del arroz de producción propia consumido en el gasto.
- **E3:** comprador neto de arroz (compra > producción propia consumida). Es una aproximación basada en el consumo: no hay datos de producción ni ventas de arroz en 1997 (D7.3).
- En las regresiones, E1 entra centrada en su media muestral y en unidades de 10 puntos porcentuales.

**Especificaciones.** Misma muestra principal (2.472 niños; los NA de E1 salen solo de estas regresiones). EE agrupados por comunidad.
- **(a)** columna (4) + Dosis × E1 + E1.
- **(b)** (a) + Dosis × pobre + Dosis × urbano + Dosis × ln gasto per cápita (sus términos principales ya están en X).
- **(c)** (b) con EF de comunidad en lugar de provincia. La dosis y lo que solo varía entre comunidades quedan absorbidos; la interacción se identifica con hogares de la misma comunidad (misma alza, distinta exposición).
- **Descriptivas:**
  - efecto de la dosis (columna 4) para E1 = 0 y por terciles de E1 > 0;
  - efecto por comprador neto frente al resto;
  - magnitud en el p25 y el p75 de E1, en HAZ y cm.

**Placebo de la interacción.**
- Muestra: cohorte de 1993 sin los 684 que están en las dos cohortes.
- Modelo: ΔHAZ 1993→1997 sobre Dosis × E1 de 1993, con análogos de (b) y (c).
- Controles disponibles en 1993: edad, sexo, pobre, urbano y ln gasto per cápita de 1993, más ln P1997.
- Se espera ≈ 0. Se reporta su efecto mínimo detectable.

**Regla de lectura (fijada antes de estimar).**
- La especificación de referencia para la segunda pregunta es **(c)**. (a) y (b) muestran cuánto cambia la interacción al controlar pobreza, zona y comunidad.
- **Una sola prueba principal:** el coeficiente de Dosis × E1 en (c), bilateral, α = 0,05.
- Todo lo demás (a, b, terciles, comprador neto, placebo, robustez, las seis interacciones del 30-nov) es descriptivo o de robustez y va sin Holm.
- Un coeficiente negativo de Dosis × E1 significa que el alza daña más el crecimiento en los hogares que gastaban una mayor parte de su presupuesto en arroz comprado.
