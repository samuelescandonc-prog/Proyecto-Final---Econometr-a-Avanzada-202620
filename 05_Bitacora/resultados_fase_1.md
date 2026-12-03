# Resultados · Fase 1 (construcción de la base)

**Qué se hizo.** Cuatro scripts nuevos y uno de utilidades, corridos desde
`00_main.R` (`07_Log/fase_1.log`):
- `02_precios.R`: precio por comunidad, tres construcciones y la dosis.
- `03_haz.R`: HAZ OMS de las dos cohortes y chequeo del corte de 60 meses.
- `04_x1997.R`: controles de 1997, con la línea de pobreza verificada contra el PDF.
- `05_muestra.R`: flujo, bases y descriptivas.

Antes de la fase se movieron fuera de `01_Datos/` los archivos que no son de
RAND (D0.7); el conteo de `.dta` no cambió.

## Cifras clave

**Flujo de la muestra principal** (`04_Resultados/Tablas/flujo_muestra.csv`):

| Paso | Niños | Comunidades | Perdidos | Motivo |
|---|---:|---:|---:|---|
| 1. Miembro en 1997, 0-5 años | 3.851 | 312 | — | — |
| 2. Hogar en comunidad IFLS en 1997 | 3.369 | 312 | 482 | fuera de las comunidades IFLS |
| 3. Comunidad con dosis | 3.162 | 296 | 207 | sin precio válido en algún año |
| 4. Talla y edad en 1997 | 2.699 | 294 | 463 | sin talla o sin fecha de nacimiento |
| 5. HAZ válido en 1997 | 2.645 | 294 | 54 | fuera de ±6 |
| 6. Talla y edad en 2000 | 2.481 | 293 | 164 | no medido en 2000 |
| 7. HAZ válido en 2000 | **2.472** | **293** | 9 | fuera de ±6 |

**Dosis** (`precio_construcciones.csv`, `precio_dosis_descriptivas.csv`, `descriptivas_dosis_dhaz.csv`):

| Construcción | Comunidades | Mediana | p1 / p99 | Cambian composición |
|---|---:|---:|---|---:|
| (i) mediana de todos | 298 | 0,700 | 0,198 / 1,528 | 140 |
| (ii) por fuente común | 298 | 0,713 | 0,018 / 1,608 | 109 |
| **(iii) calidad media (principal)** | 296 | 0,700 | 0,072 / 1,564 | **105** |

- Correlaciones entre construcciones: 0,85-0,94. Con solo kg quedan 243 comunidades (correlación 0,96 con la principal).
- Precio mediano: 1.200 → 2.100 Rp/kg.
- En las 293 comunidades de la muestra, la dosis tiene media 0,753, DE 0,317, p10 0,385, mediana 0,700 y p90 1,200.
- La provincia explica el 12,5 % de la varianza de la dosis.

**HAZ** (`haz_resumen_olas.csv`, `haz_corte_60m.csv`):
- En la muestra, el HAZ de 1997 es −1,766 (DE 1,521) y el de 2000 es −1,736 (DE 1,075).
- ΔHAZ: media +0,029, DE 1,315.
- 109 niños (4,4 %) tienen |ΔHAZ| > 3.
- 1.410 de 2.880 niños con HAZ en las dos olas cruzan los 60 meses entre 1997 y 2000.
- Salto en 60 meses: 0,149 (EE 0,120; p = 0,215), sin evidencia de un salto artificial.

**Descriptivo sin controles** (`dhaz_por_tercil_dosis.csv`): el ΔHAZ medio pasa
de +0,105 en el tercil bajo de dosis a +0,041 en el medio y −0,058 en el alto.
No es una estimación.

**Anticipación (marcas):**
- 34 comunidades de la muestra (200 niños) tienen algún precio de 1997 levantado en 1998. La unión en todo el país son 38, no 36 (ver D1.10).
- 67 niños de la muestra se midieron en 1998.
- La prueba principal queda con 2.225 niños en 258 comunidades.
- Variante con las 96 comunidades con algún hogar entrevistado en 1998: en la muestra son 88 comunidades y 658 niños.

**Placebo** (`flujo_placebo.csv`):
- Quedan 2.296 niños en 285 comunidades de 1997.
- ΔHAZ 1993→1997: media −0,052, DE 1,444.
- 684 niños están también en la muestra principal.

**Controles** (`controles_imputados.csv`): ningún control supera el 20 % imputado.
El máximo es la educación de la madre (3,8 %). Pobres: 23,3 % de los niños de
la cohorte con gasto.

## Qué aporta a la pregunta
Deja lista la base que identifica β: la variación de la dosis entre comunidades
de una misma provincia, una dosis cuya composición de reportes cambia lo menos
posible entre años, y un ΔHAZ medido con la misma regla en las tres olas.

## Supuestos que toca
- S5 (desgaste): la pérdida mayor ocurre antes del alza; queda la prueba según la dosis.
- S2 (no anticipación): marcas listas.
- S1 (placebo): cohorte lista.
- S3: sequía e incendio de 1997 y kabupaten listos.

## Abierto
- Confirmar la principal de la dosis: el criterio eligió (iii) por un margen pequeño.
- Confirmar el 38 frente al 36 en la anticipación.
- Decidir el trato de los 684 niños que están en las dos cohortes (fase 3).
- Faltan puskesmas y mercado entre los controles de la comunidad.
