# Resultados · Fase 0 (estructura e inventario)

**Qué se hizo.** Se creó la estructura de carpetas, `00_main.R` (pacman, semilla,
borra `02_Bases/` y `04_Resultados/`, corre `03_Scripts/` en orden y guarda
`07_Log/corrida_completa.log`) y `03_Scripts/01_inventario.R`, que cuenta los
`.dta` por ola y comprueba que existen los módulos y variables previstos.
Salida completa: `07_Log/fase_0.log`.

**Cifras clave** (`07_Log/fase_0.log`):

| Ola | Hogar (.dta) | Comunidad (.dta) |
|---|---:|---:|
| IFLS1 (1993) | 109 | 53 |
| IFLS2 (1997) | 128 | 69 |
| IFLS3 (2000) | 139 | 91 |
| IFLS4 (2007) | 171 | 119 |
| IFLS5 (2014) | 152 | 150 (+5 en Documentation) |

`Recursos/`: 7 scripts de R y 1 do-file (DiD con `fixest`, EE agrupados,
bootstrap, RCT/balance, matching, IV, RD).

**Variables.** De las previstas faltan solo nombres que se resuelven en la
fase 1: la fecha de medición de 2000 está en `bus2_1` (`us17bmtb`…), no en
`bus1_1`; el posyandu de 1997 se une a la comunidad por los 4 primeros dígitos
de `fcode`; en `pos_h` de 2000 la llave es `commid00`; `bk2_hpj` de 2000 no
trae `hpj1type` (formato ancho); `b1_ks3` usa otro nombre para el valor anual.

**Qué aporta a la pregunta.** Confirma que están los tres insumos: talla en
1993/1997/2000, precios comunitarios del arroz en 1997 y 2000 con las mismas
dos fuentes, y el enlace de personas y comunidades entre olas.

**Supuestos que toca.** Ninguno todavía; `supuestos.md` tiene los enunciados.

**Abierto.** Fijar las reglas del precio (fuentes, agregación, unidades,
winsorización), la fecha de nacimiento y el trato de las mediciones de 1998.
