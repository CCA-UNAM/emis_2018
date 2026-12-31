# DIETE 4.1

Cambios en la asignación espacial de fuentes móviles (`MSpatial.exe`) y en el huso horario de las fuentes de área.

## Qué cambia en los resultados
- Se corrige el huso horario `im` (columna final de `M_*.csv` y huso usado por `Atemporal.exe`) para el inventario 2018:
  - Baja California Sur: 8 a 7.
  - Nayarit, Sinaloa y Sonora: 6 a 7.
  - Bahía de Banderas (18020): 6 (Zona Centro, no cambia).
  - Quintana Roo: 6 a 5 en `MSpatial.exe`.
  - Baja California (2) y Chihuahua (8) no cambian (8 y 7).
- En `prueba2` y `centro` solo cambia Nayarit (sin Bahía de Banderas). `salida.csv`, `salida2.csv`,
  `gri_movil.csv` y las emisiones de `M_*.csv` son idénticos a la versión 4.0.
- Fuentes oficiales: Ley del Sistema de Horario (DOF 29-12-2001; reformas DOF 06-01-2010 y 31-01-2015),
  Decreto del horario estacional (DOF 01-03-2002; reforma DOF 28-04-2017) y, para 2022 en adelante,
  Ley de los Husos Horarios (DOF 28-10-2022; reforma DOF 29-11-2022).

## Qué se agrega
- Avisos de municipios con emisiones sin vialidades o sin carreteras (conteo y lista corta).
- Balance de masa por contaminante en la salida de MSpatial (razón ≈ 1 solo con municipios completos).
- Búsqueda binaria para el huso horario por celda.

## Conocido
- La asignación de husos vale solo para 2018. Desde 2022 Chihuahua está en UTC-6 (salvo Janos, Ascensión,
  Juárez, Práxedis G. Guerrero y Guadalupe) y no hay horario de verano fuera de la frontera norte.
- El horario de verano se aplica igual a todos los husos.
- `sort_uniq.F90` accede fuera de rango en `Merge` (no afecta resultados; falla con `-fcheck=bounds`).
- Verificado: la correspondencia clave–nombre de Bahía de Banderas (18020) y de los municipios fronterizos de Chihuahua
  (08005 Ascensión, 08015 Coyame del Sotol, 08028 Guadalupe, 08035 Janos, 08037 Juárez, 08042 Manuel Benavides,
  08052 Ojinaga y 08053 Praxedis G. Guerrero) coincide con el ITER del Censo 2020 de INEGI.
- Pendiente, solo para inventarios posteriores a 2022 (en 2018 todo Chihuahua estaba en UTC-7): los cinco municipios
  de Chihuahua que conservan UTC-7 (Ascensión, Guadalupe, Janos, Juárez y Praxedis G. Guerrero) aparecen por nombre en el
  art. 5 de la Ley de los Husos Horarios, pero el huso efectivo sale de la base IANA y de Wikipedia, porque la ley lo expresa
  por meridiano; no se contrastó con otra fuente oficial.
- Ninguna corrida real incluye los estados 2, 3, 8 ni 23; BCS y Quintana Roo se verificaron solo con una prueba sintética.

## Actualizar
`configure` y los `Makefile.in` ya están regenerados (autoconf 2.73 / automake 1.20) y reportan DIETE 4.1:
basta `./configure && make`. Con otras versiones de autotools puede ser útil `autoreconf -i`.

Pull request: https://github.com/CCA-UNAM/emis_2018/pull/11
