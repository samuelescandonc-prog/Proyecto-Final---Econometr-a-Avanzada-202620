# Supuestos de identificación

Notación: niño i, comunidad de residencia en 1997 c, provincia p. Dosis
D_c = (P_c,2000 − P_c,1997) / P_c,1997. Resultado potencial Y_it(d): HAZ del
niño en el año t si su comunidad hubiera tenido dosis d. ΔY_i(d) = Y_i,2000(d) − Y_i,1997.
X_i: características de 1997.

Cada supuesto tiene (i) enunciado formal, (ii) intuición, (iii) qué veríamos si
fallara, (iv) prueba con cifras y ruta, (v) veredicto. Las partes (iv) y (v) se
llenan en las fases 1-4; hasta entonces dicen «pendiente».

## Resumen de veredictos (fase 6; manda sobre los veredictos de cada sección)

Escala:
- **respaldado**: la prueba tiene potencia y no encuentra violación.
- **debilitado**: la evidencia va en contra del supuesto.
- **no informativo**: la prueba no tiene potencia para detectar una violación del tamaño de β.
- **no verificable**: no hay prueba posible con estos datos.

| Supuesto | Componente | Veredicto | Evidencia (ruta) |
|---|---|---|---|
| S1 | Placebo 1993→1997 | **No informativo** | β_pre = −0,011 (EE 0,127). El MDE al 80 % es 2,80 × 0,127 = 0,36 > \|β\| = 0,32: no detectaría una tendencia previa del tamaño del efecto (`fase3_triple.csv`) |
| S1 | Sensibilidad (Rambachan y Roth) | Debilitado (moderado) | Quiebre en M̄ = 0,85 < 1 (`fase3_honestdid.csv`) |
| S1/S3 | Regresión a la media por el HAZ de 1997 | **Debilitado** | El HAZ de 1997 sube con la dosis: +0,323 (p 0,026), concentrado en < 24 meses (+0,755; p 0,017) y en medidos acostados (+0,633; p 0,048). No es un rasgo estable: en 1993 las comunidades de mayor alza tenían niños más bajos (−0,302; p 0,055) (`fase6_balance_haz.csv`). Acotado por el bracketing, abajo |
| S1 | Versión fuerte (sin selección en el efecto) | No verificable | — |
| S2 | No anticipación | **Respaldado** | Sin lo medido en 1998, β = −0,384 (0,164) (`fase3_anticipacion.csv`) |
| S3 | Balance de observables | **Debilitado** | F conjunta p 0,013. Fallan agua por tubería en la comunidad (+0,17 DE por DE de dosis; p 0,008), urbano (+0,14; p 0,035) y HAZ de 1997 (p 0,026). ln P1997 (−0,56; p < 0,001) ya está controlado (`fase6_balance_fallan.csv`) |
| S3 | Sequía/incendio de 1997 | **Respaldado** | β = −0,318 al controlarlos (`fase3_choques.csv`) |
| S3 | Choques de kabupaten (EF de kabupaten) | **No informativo** | β = −0,076 (EE 0,302). El MDE (80 %) es 0,85, 2,6 veces \|β\|. Aunque el 33 % de la varianza de la dosis está dentro de kabupaten, solo 223 comunidades en 73 kabupaten aportan variación (`fase6_kabupaten.csv`) |
| S4 | Derrames entre comunidades | **Debilitado** (interpretación ambigua) | La dosis de las vecinas (−0,448; p 0,035) predice más que la propia (−0,031). Con 4 reportes de precio por comunidad-año en promedio, el error de medición del precio propio puede producir el mismo patrón que un derrame. Sin IV no se separan (`fase3_sutva.csv`, `fase6_reportes_vecinas.csv`) |
| S5 | Desgaste | **Respaldado** | Con EF de provincia: −0,033 (p 0,31); pasos 1997→2000 ≈ 0 (`fase3_desgaste.csv`) |
| S6 | Linealidad | **No informativo** | T3 − T1 = −0,087 (EE 0,082) frente a −0,195 implicado. La diferencia (0,11) es menor que 1,96 × EE (`fase3_linealidad.csv`) |
| S7 | Sin tendencias diferenciales por exposición (fase 7) | **No informativo**, con señales en contra | Placebo de D × E1: +0,173 (EE 0,118), MDE 0,33 > \|θ\| = 0,111. Con el HAZ de 1997, θ cae de −0,111 a −0,035 (`fase7_interaccion.csv`) |

## Bracketing: DiD frente a dependencia del rezago (Angrist y Pischke, cap. 5)

`04_Resultados/Tablas/fase6_bracketing.csv`:

| Modelo | β | IC 95 % |
|---|---:|---|
| DiD / efectos fijos, columna (4) | −0,320 | [−0,601; −0,040] |
| Dependencia del rezago, (4) + HAZ de 1997 | −0,210 | [−0,389; −0,031] |

**Por qué acotan el efecto.** Son dos supuestos de identificación distintos y no anidados:
- **DiD:** sin el alza, los niños de comunidades de alza alta y baja habrían tenido el mismo *cambio* de HAZ. Las diferencias de nivel en 1997 son permanentes y se eliminan al diferenciar.
- **Rezago:** condicional en el HAZ de 1997, el HAZ de 2000 sin alza sería igual. Las diferencias de nivel en 1997 son en parte transitorias y revierten.

Angrist y Pischke (cap. 5, sección sobre efectos fijos frente a rezago del resultado) muestran una propiedad: si el modelo correcto es el de efectos fijos y se estima con el rezago, el efecto queda sesgado en una dirección; si el correcto es el del rezago y se estima con efectos fijos, en la dirección opuesta. Por eso las dos estimaciones acotan el efecto verdadero desde lados opuestos. (La referencia es al libro *Mostly Harmless Econometrics*, 2009, cap. 5; la sección exacta no se cotejó contra el texto en esta sesión.)

Aquí los niños de comunidades de mayor alza tenían un HAZ de 1997 más alto. Si parte de esa ventaja era transitoria (ruido de medición en bebés, que es lo que sugiere el diagnóstico por edad y método), el DiD atribuye a la dosis la reversión de esa ventaja y exagera el efecto negativo. Si era permanente, controlar por el rezago lo subestima.

Bajo cualquiera de los dos supuestos, el efecto de +100 % de alza queda entre −0,21 y −0,32 HAZ. Ambos IC excluyen el 0 con EE agrupados por comunidad (no con agrupamiento por provincia; ver S1 y la fase 4).

## S1. Tendencias paralelas condicionales (y versión fuerte)

- (i) Débil: E[ΔY_i(0) | D = d, X, p] = E[ΔY_i(0) | D = d', X, p] para todo d, d'. Fuerte (dosis continua): además, E[ΔY_i(d) − ΔY_i(0) | D = d, X, p] = E[ΔY_i(d) − ΔY_i(0) | X, p], es decir, sin selección en el efecto según la dosis.
- (ii) Sin diferencias en el alza, los niños de comunidades de alza alta y baja de la misma provincia y con las mismas X habrían crecido igual entre 1997 y 2000. Con solo la débil, β mezcla el efecto causal con diferencias de efecto entre comunidades según su dosis; con la fuerte, β es la respuesta causal promedio a la dosis.
- (iii) Un «efecto» de la dosis de 1997-2000 sobre el crecimiento de 1993-1997 (placebo ≠ 0).
- **Soporte de la dosis (conecta con S6).** Ninguna comunidad tiene dosis 0: la dosis winsorizada va de +0,072 a +1,564 (mínimo de la muestra: +7,2 %; `04_Resultados/Tablas/precio_dosis_descriptivas.csv`). La cruda llega a −0,82 en una comunidad, que la winsorización sube al corte p1. ΔY(0) queda fuera del soporte observado. Por eso β no compara «con alza» frente a «sin alza»: compara dosis altas con dosis bajas, y su lectura como efecto de +100 % frente a 0 extrapola linealmente hasta d = 0. Lo que se identifica con los datos son las diferencias E[ΔY(d) − ΔY(d')] dentro del soporte. La validez de llevarlo a d = 0 depende de la linealidad (S6).
- **Regresión a la media (también S3).** El HAZ de 1997 es más ruidoso que el de 2000 en la muestra principal: DE 1,521 frente a 1,075 (`descriptivas_dosis_dhaz.csv`). Parte de ΔHAZ es reversión del error de 1997, ΔHAZ = ΔHAZ* − e_1997 + e_2000. Eso no sesga β si e_1997 no se relaciona con la dosis condicional en X y la provincia; si las comunidades de mayor alza tuvieran más error de medición en 1997, sí lo sesgaría. Pruebas: balance del HAZ de 1997 sobre la dosis con EF de provincia (fase 3) y robustez con el HAZ de 1997 como control (fase 4).
- **Límite del placebo.** El HAZ de 1993 es más ruidoso: 3,1 % de las mediciones con edad quedan fuera de ±6, frente a 1,2 % en 1997 (99 de 3.217 frente a 69 de 5.611; `04_Resultados/Tablas/haz_resumen_olas.csv`). Además, el DE del ΔHAZ de la placebo es 1,444, frente a 1,315 en la principal. Esto resta potencia: un placebo no significativo es evidencia débil a favor de S1. Por eso se reportan el intervalo y la sensibilidad de Rambachan y Roth, no solo el p.
- **Escalera (fase 2, `fase2_escalera.csv`):** β = −0,246 sin EF de provincia y −0,321 con ellos. La variación entre provincias confunde, así que el supuesto relevante es el paralelismo dentro de provincia. El panel sin provincia × año da −0,220 (EE 0,133).
- (iv) Fase 3 (`04_Resultados/Tablas/fase3_triple.csv`, `fase3_honestdid.csv`, `fase3_balance.csv`):
  - Placebo 1993→1997: β_pre = −0,011 (EE 0,127; p 0,93; 1.612 niños), sin los 684 de las dos cohortes.
  - β_post = −0,324 (0,141).
  - Triple diferencia: −0,313 (0,173; p 0,071). Con los 684: −0,239 (0,198).
  - Rambachan y Roth (magnitudes relativas, un periodo previo): IC de β_post [−0,602; −0,042] con M̄ = 0; **M̄ de quiebre = 0,85**.
  - Pero el HAZ de 1997 está desbalanceado según la dosis: +0,323 (0,144; p 0,026). Con la regresión a la media de un HAZ de 1997 ruidoso, eso empuja β hacia valores negativos (fase 4: control por HAZ de 1997).
- (v) **Debilitado.** No hay tendencia previa detectable, pero el placebo es poco preciso (EE 0,127, del orden de β). El quiebre llega antes de M̄ = 1, y el desbalance del HAZ inicial abre una vía de sesgo por regresión a la media. Sobre la versión fuerte (sin selección en el efecto según la dosis) los datos no dicen nada: no es verificable.
- Fase 4 (`fase4_robustez.csv`):
  - Con el HAZ de 1997 como control, β = −0,210 (0,091; p 0,021). La regresión a la media explica cerca de un tercio de β, pero no lo anula.
  - Sin \|ΔHAZ\| > 3, β = −0,154 (0,101; p 0,128).
  - Con inferencia por provincia (wild bootstrap, 13 conglomerados), p = 0,342.

## S2. No anticipación

- (i) Y_i,1997(d) = Y_i,1997(0) para todo d: la talla de 1997 no responde al alza posterior.
- (ii) La medición de 1997 es anterior a la crisis del arroz.
- (iii) Que el β cambie al quitar los niños o comunidades medidos en 1998.
- (iv) `fase3_anticipacion.csv`:

  | Muestra | β | EE | Niños | Comunidades |
  |---|---:|---:|---:|---:|
  | Sin comunidades con precio de 1997 levantado en 1998 ni niños medidos en 1998 | −0,384 | 0,164 | 2.225 | 258 |
  | Sin libro 2 de 1998 | −0,402 | 0,156 | — | — |
  | Sin las 96 comunidades con algún hogar en 1998 | −0,393 | 0,192 | 1.795 | 204 |
  | Solo sin los niños medidos en 1998 | −0,397 | 0,143 | — | — |

- (v) **Respaldado.** Quitar lo medido en 1998 no acerca β a 0; lo vuelve algo más negativo, como se esperaría si parte de las mediciones de 1997 ya traían algo del alza.

## S3. Exogeneidad de la dosis frente a otros choques y causalidad inversa

- (i) La dosis es independiente de los choques locales simultáneos al crecimiento (sequía, incendios, disturbios, choques de ingreso que mueven el precio), condicional en X, p y ln P_1997.
- (ii) Las comunidades con más alza no lo tuvieron por un choque que por sí mismo frenara el crecimiento de los niños.
- (iii) Desbalance de X de 1997 según la dosis; β que cambia con indicadores de sequía/incendio o con efectos fijos de distrito. También un HAZ de 1997 desbalanceado según la dosis, que movería β por regresión a la media (ver S1).
- (iv) Fase 3:
  - Balance con EF de provincia (`fase3_balance.csv`): F conjunta = 1,97 (p 0,013). Desbalanceadas: urbano (+0,225; p 0,035), agua por tubería en la comunidad (+0,272; p 0,008) y HAZ de 1997 (+0,323; p 0,026). Las demás X, incluida la sequía/incendio de 1997, no se relacionan con la dosis.
  - Choques simultáneos (`fase3_choques.csv`): con sequía o incendio de 1997, β = −0,318 (0,140), sin cambio.
  - **Con EF de kabupaten: β = −0,076 (0,302; p 0,80)**. Identifican solo 223 comunidades en 73 kabupaten; 70 están solas.
  - Causalidad inversa (choques de ingreso local que suben el precio): no hay prueba directa. El gasto de 1997 no se relaciona con la dosis (ln gpc +0,065; p 0,47).
- (v) **Debilitado.** Los choques climáticos de 1997 no explican β, pero:
  - hay desbalance conjunto en X observables;
  - la señal desaparece dentro de kabupaten (aunque el EE se duplica, así que tampoco se rechaza −0,32);
  - un choque regional (de kabupaten) correlacionado con la dosis sigue siendo posible.

## S4. SUTVA / sin derrames

- (i) Y_it(d_c) depende solo de la dosis de su comunidad, no de las de otras comunidades.
- (ii) Mercados vecinos y migración no transmiten el alza de una comunidad al crecimiento de los niños de otra.
- (iii) Efectos que dependen de la dosis de las comunidades vecinas; migración según la dosis.
- (iv) `fase3_sutva.csv` (1.804 niños, 223 comunidades con vecinas en su kabupaten):
  - Dosis propia −0,031 (0,236); dosis media de las vecinas **−0,448 (0,211; p 0,035)**.
  - Mudanza fuera de la comunidad de 1997 entre 1997 y 2000: 8,9 % de los niños; +0,042 por +100 % (0,030; p 0,17).
- (v) **Debilitado.** No hay migración selectiva por la dosis. Pero el crecimiento se asocia más con la dosis de las comunidades vecinas que con la propia. Eso es coherente con un mercado del arroz integrado a nivel de kabupaten (el precio relevante para el hogar no es solo el de su comunidad) y con derrames entre comunidades. β debe leerse como el efecto del alza en el entorno de mercado del niño, medido con error por el precio de su comunidad.

## S5. Desgaste no relacionado con la dosis

- (i) Pr(en la muestra | D, X, p) no depende de D, o la selección no se relaciona con ΔY(·).
- (ii) Los niños que salen de la muestra no salen más donde el arroz subió más.
- (iii) Pendiente de la probabilidad de permanecer sobre la dosis ≠ 0.
- (iv) Fase 1 (descriptivo): de 3.851 niños quedan 2.472 (`04_Resultados/Tablas/flujo_muestra.csv`). La mayor pérdida ocurre antes del alza: 482 hogares fuera de las comunidades IFLS y 463 sin talla o sin fecha en 1997. Entre 1997 y 2000 se pierden 173 de 2.645 (6,5 %). La prueba formal según la dosis va en la fase 3 (`02_Bases/base_desgaste.rds`, marcas `paso1`-`paso7`).
- (iv, fase 3) `fase3_desgaste.csv`, entre los 3.162 niños con dosis:

  | Probabilidad (por +100 %) | Sin EF | Con EF de provincia |
  |---|---|---|
  | Llegar a la muestra final | −0,086 (p 0,021) | −0,033 (p 0,31) |
  | Tener talla y edad en 1997 | −0,094 (p 0,007) | −0,044 (p 0,16) |
  | Pasos de 1997 a 2000 | \|coef\| ≤ 0,007 | (≤ 0,007) |

- (v) **Respaldado.** El desgaste posterior a 1997 no depende de la dosis. La menor cobertura de la medición de 1997 en comunidades de mayor alza es anterior al alza, viene sobre todo de diferencias entre provincias (que la especificación absorbe) y deja de ser significativa con EF de provincia.

## S6. Linealidad de la respuesta a la dosis

- (i) E[ΔY(d) − ΔY(0)] = β·d en el soporte de la dosis.
- (ii) Doblar el alza dobla el efecto.
- (iii) Coeficientes por tercil de la dosis que no crecen proporcionalmente.
- Relación con S1: como no hay dosis 0 en el soporte (mínimo +7,2 %), la linealidad es lo que permite leer β como el efecto de +100 % frente a 0. Sin ella, solo se identifican los contrastes dentro del soporte (por ejemplo, el tercil alto frente al bajo).
- (iv) `fase3_linealidad.csv` (terciles de la dosis dentro de provincia, especificación 4):

  | Contraste | Coeficiente | Implicado por β lineal |
  |---|---|---:|
  | T2 − T1 | +0,008 (0,065) | −0,085 |
  | T3 − T1 | −0,087 (0,082) | −0,195 |

  Dosis media: 0,47 / 0,73 / 1,08.
- (v) **Debilitado / no verificable con precisión.** La respuesta parece plana en el rango bajo-medio y negativa solo en el tercil alto, de menor tamaño que la lineal. Los EE no permiten rechazar ni la linealidad ni la ausencia de efecto por tercil. La lectura de +100 % frente a 0 depende de una extrapolación que estos datos no sostienen con firmeza.

## S7. Sin tendencias diferenciales por exposición asociadas a la dosis (fase 7)

Notación: E_i es la participación del arroz comprado en el gasto del hogar en 1997 (E1) y c la comunidad. Parámetro: θ en ΔY_i = … + θ·D_c·E_i + …, estimado con EF de comunidad (especificación (c)).

- **(i) Formal.** Dentro de una comunidad, sin el alza, la diferencia de crecimiento entre hogares más y menos expuestos no depende de la dosis de la comunidad: ∂/∂D { E[ΔY_i(0) | E_i = e, c] − E[ΔY_i(0) | E_i = e', c] } = 0. Es decir, E[ΔY_i(0) | E_i, X_i, c] = α_c + g(E_i, X_i), sin término D_c·E_i. Para leer θ como el efecto de la exposición sobre la respuesta causal a la dosis, hace falta además que la heterogeneidad del efecto no venga de otra característica correlacionada con E_i y no controlada (en (b) y (c) se controlan pobreza, zona y gasto, cada una interactuada con la dosis).
- **(ii) Intuitivo.** En una misma comunidad (misma alza), los niños de hogares que gastaban más en arroz comprado y los de hogares que gastaban menos habrían crecido igual sin el alza, o su brecha habría sido la misma en comunidades de alza alta y baja.
- **(iii) Qué veríamos si fallara.**
  - Un «efecto» de D × E sobre el crecimiento antes del alza (placebo 1993→1997 ≠ 0).
  - Que D × E predijera el HAZ de 1997 dentro de la comunidad.
  - Que θ cambiara mucho al controlar por el HAZ inicial o al quitar los cambios extremos.
- **(iv) Pruebas** (`04_Resultados/Tablas/fase7_interaccion.csv`, `fase7_balance.csv`; `07_Log/fase_7.log`):

  | Prueba | θ por +100 % de alza y +10 pp de E1 | EE | p | n / comunidades |
  |---|---:|---:|---:|---|
  | (c) principal | −0,111 | 0,069 | 0,109 | 2.460 / 283 |
  | Placebo, análogo de (c) | **+0,173** | 0,118 | 0,143 | 1.581 / 261 |
  | Placebo, análogo de (b) | +0,140 | 0,085 | 0,100 | — |
  | (c) + HAZ de 1997 (acotamiento) | **−0,035** | 0,060 | 0,56 | — |
  | (c) sin \|ΔHAZ\| > 3 | −0,113 | 0,061 | 0,062 | 2.351 / 283 |

  - Placebo: E1 de 1993; cohorte sin los 684. Su MDE al 80 % es 0,33, tres veces \|θ\|.
  - En (c), `fixest` descarta 10 niños en comunidades con un solo niño (*singletons*).
  - **Balance:**
    - Dentro de comunidad, E1 predice un HAZ de 1997 más bajo: −0,105 por +10 pp (EE 0,026; p < 0,001). Con pobreza, zona y gasto: −0,086 (p 0,003).
    - D × E1 no predice el HAZ de 1997: +0,106 (EE 0,093; p 0,25).
- **(v) Veredicto: no informativo, con señales en contra.**
  - El placebo no tiene potencia para detectar una tendencia diferencial del tamaño de θ (MDE 0,33). Su signo es opuesto (+0,17) y su magnitud supera la de θ.
  - El acotamiento por el HAZ de 1997 reduce θ en dos tercios (de −0,111 a −0,035). La interacción es sensible a la misma regresión a la media que afecta a β.
  - Los hogares más expuestos tenían niños más bajos en 1997 dentro de la comunidad. No hay evidencia de que eso dependa de la dosis, pero la prueba es imprecisa.
  - La interacción no está identificada con firmeza. El intervalo de acotamiento [−0,111; −0,035] no excluye el 0 en ninguno de sus extremos.
