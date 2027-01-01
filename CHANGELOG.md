# Registro de cambios

## [Sin publicar]

Corrección en la rama `fix/movil-temp-lunes`; no forma parte de la versión 4.1 publicada. Sin fusionar.

### Corregido
- **`Sources/movil_temp.F90`, `crea_perfil`: el perfil horario de los lunes en fuentes móviles.** La condición
  `daytype.ge.2 .or. daytype.le.6` (martes a sábado) era siempre verdadera. El lunes (`daytype=1`) se asignaba
  primero el perfil de domingo (`temporal_domi.nc`, índice 3) y después se sobrescribía con el de entre semana
  (`temporal_week.nc`, índice 1), de modo que `temporal_domi.nc` nunca se usaba. Ahora la condición es
  `daytype.ge.2 .and. daytype.le.6` y el lunes usa el perfil de domingo en las primeras horas del día de salida
  (las últimas horas locales del domingo anterior, rama `m+l>hday`), con el factor semanal del domingo, como ya
  hacen las celdas sin perfil gridded (`temporal_wkend.txt`). El resto de las horas del lunes sigue con el perfil
  de entre semana.
  **Cambia el resultado SOLO de los lunes en fuentes móviles** de las celdas con perfil gridded (dominio del centro
  de México). No cambian los martes a sábado ni los domingos (`daytype=7`), ni las celdas sin perfil gridded. Tampoco
  cambia el tratamiento de los domingos que `crea_anio_csv` marca con `day_type` 6.
## [4.1] - 30/12/2026

### Cambiado
- **Husos horarios (`im`) en `Sources/movil_spatial.F90` (MSpatial.exe) y `Sources/atemporal.F90` (`huso_horario`).**
  `im` es el huso estándar en horas al oeste de UTC (5, 6, 7 u 8); el horario de verano se aplica aparte.
  La condición anterior (`iedo.eq.8 .or. iedo.eq.18 .and. iedo.eq.25 .and. iedo.eq.26`) solo se cumplía
  para Chihuahua (8). Ahora, para el inventario 2018:
  - Baja California (2): 8 (Zona Noroeste).
  - Baja California Sur (3), Chihuahua (8), Nayarit (18), Sinaloa (25) y Sonora (26): 7 (Zona Pacífico).
    Cambian de 6 a 7 Nayarit, Sinaloa y Sonora, y de 8 a 7 Baja California Sur. Chihuahua ya tenía 7.
  - Bahía de Banderas (clave 18020, Nayarit): 6 (Zona Centro).
  - Quintana Roo (23): 5 (Zona Sureste). En `movil_spatial.F90` estaba en 6; `atemporal.F90` ya usaba 5.
  - Los demás estados: 6.
  Fuentes oficiales: Ley del Sistema de Horario en los Estados Unidos Mexicanos (DOF 29-12-2001, con
  reformas DOF 06-01-2010 y 31-01-2015) y Decreto del horario estacional (DOF 01-03-2002, reforma
  DOF 28-04-2017). Esta asignación solo vale para 2018: desde la Ley de los Husos Horarios
  (DOF 28-10-2022, reforma DOF 29-11-2022) Chihuahua está en la Zona Centro (UTC-6), salvo cinco municipios
  fronterizos, y el horario de verano se eliminó. En las pruebas (`prueba2`, `centro`) solo cambia
  Nayarit (6 a 7), sin Bahía de Banderas; esos dominios no incluyen los estados 2, 3, 8 ni 23.
- `count` en MSpatial: la búsqueda de `im2` por celda usa búsqueda binaria sobre `grid2` (ya ordenada por
  `SortUnique`) en lugar de una búsqueda lineal. Salidas idénticas.
- `sf`, `hf` y `en_emis` (usadas en los avisos) son `allocatable`.
- `configure`, `aclocal.m4` y los `Makefile.in` se regeneraron con autoconf 2.73 / automake 1.20 (antes 2.72 / 1.17)
  y reportan DIETE 4.1; `autoreconf -i` ya no es necesario para esta versión.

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
- El horario de verano se aplica igual a todos los husos (abril a octubre); Sonora y Quintana Roo no lo tienen
  y la franja fronteriza usa el calendario de EE.UU. (marzo a noviembre).
- Para inventarios posteriores a 2022 hay que revisar `im` (Chihuahua, y el fin del horario de verano).
- Verificado: la correspondencia clave–nombre de Bahía de Banderas (18020) y de los municipios fronterizos de Chihuahua
  (08005 Ascensión, 08015 Coyame del Sotol, 08028 Guadalupe, 08035 Janos, 08037 Juárez, 08042 Manuel Benavides,
  08052 Ojinaga y 08053 Praxedis G. Guerrero) coincide con el ITER del Censo 2020 de INEGI.
- Pendiente, solo para inventarios posteriores a 2022 (en 2018 todo Chihuahua estaba en UTC-7): los cinco municipios
  de Chihuahua que conservan UTC-7 (Ascensión, Guadalupe, Janos, Juárez y Praxedis G. Guerrero) aparecen por nombre en el
  art. 5 de la Ley de los Husos Horarios, pero el huso efectivo sale de la base IANA y de Wikipedia, porque la ley lo expresa
  por meridiano; no se contrastó con otra fuente oficial.
- Ninguna corrida real incluye los estados 2, 3, 8 ni 23; BCS y Quintana Roo se verificaron solo con una prueba sintética.
- `sort_uniq.F90`: `Merge` lee `list(kz)` con `kz=Finish` (fuera de rango) y falla con `-fcheck=bounds`.

## [4.0]
- Versión inicial registrada en `configure.ac` (sin etiqueta git previa). La versión 4.1 tiene la etiqueta `v4.1`.
