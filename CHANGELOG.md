# Registro de cambios

## [4.1] - 30/12/2026

### Cambiado
- `Sources/movil_spatial.F90` (MSpatial.exe): la columna `im` (huso horario) de `M_*.csv` pasa de 6 a 7 en
  Nayarit, Sinaloa y Sonora (estados 18, 25, 26); en las pruebas (`prueba2`, `centro`) solo aparece Nayarit. La condición anterior (`iedo.eq.8 .or. iedo.eq.18 .and. iedo.eq.25 .and. iedo.eq.26`)
  solo se cumplía para el estado 8. Ahora es `8 .or. 18 .or. 25 .or. 26`, con el comentario `REVISAR husos vigentes`.
  Los demás estados (incluido el 8, que ya tenía 7) y los archivos `salida.csv`, `salida2.csv` y `gri_movil.csv` no cambian.
- `count` en MSpatial: la búsqueda de `im2` por celda usa búsqueda binaria sobre `grid2` (ya ordenada por
  `SortUnique`) en lugar de una búsqueda lineal. Salidas idénticas.
- `sf`, `hf` y `en_emis` (usadas en los avisos) son `allocatable`.

### Agregado
- MSpatial imprime el conteo de municipios con emisiones y sin filas en `gri_movil.csv` (no los lista).
- MSpatial avisa, con conteo y una lista de hasta 30 claves, de los municipios con emisiones y filas en
  `gri_movil.csv` que no tienen vialidades (se pierde el 90 % de su emisión) o carreteras (el 10 %).
- MSpatial imprime un balance de masa por contaminante: inventario de los municipios con filas en
  `gri_movil.csv` frente a lo asignado a las celdas. Una razón menor que 1 indica municipios cortados por el
  dominio o sin vialidades/carreteras.

### Corregido
- Comentario de cabecera de `movil_spatial.F90` (archivos de entrada que usa realmente).

### Pendiente
- Baja California Sur (estado 3) sigue con `im=8`; en 2018 le correspondía UTC-7 (Zona Pacífico).
- Nayarit completo queda en 7, pero Bahía de Banderas (18020) está en UTC-6; Chihuahua completo queda en 6.
- `sort_uniq.F90`: `Merge` lee `list(kz)` con `kz=Finish` (fuera de rango) y falla con `-fcheck=bounds`.

## [4.0]
- Versión inicial registrada en `configure.ac` (sin etiqueta git previa).
