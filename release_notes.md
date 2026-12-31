# DIETE 4.1 (borrador)

Cambios en la asignación espacial de fuentes móviles (`MSpatial.exe`).

## Qué cambia en los resultados
- Solo cambia la columna `im` de `M_*.csv` en Nayarit, Sinaloa y Sonora (6 a 7); en `prueba2` y `centro` solo aparece Nayarit. Las celdas y las emisiones son idénticas.
- `salida.csv`, `salida2.csv` y `gri_movil.csv` son idénticos a la versión 4.0 (dominios `prueba2` y `centro`).

## Qué se agrega
- Avisos de municipios con emisiones sin vialidades o sin carreteras (conteo y lista corta).
- Balance de masa por contaminante en la salida de MSpatial.
- Búsqueda binaria para el huso horario por celda.

## Conocido
- Baja California Sur (3) sigue en `im=8`; en 2018 era UTC-7.
- Bahía de Banderas (Nayarit) y Chihuahua tienen husos distintos al del estado completo.
- `sort_uniq.F90` accede fuera de rango en `Merge` (no afecta resultados; falla con `-fcheck=bounds`).

## Actualizar
`configure` no se regeneró: ejecute `autoreconf -i` para que el paquete reporte la versión 4.1.
