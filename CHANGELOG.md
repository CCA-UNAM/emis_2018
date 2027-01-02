# Registro de cambios

## [Sin publicar]

Cambios posteriores a la versión 4.1 publicada. Las correcciones de `Sources/area_espacial.F90` y `Sources/t_puntal.F90` se fusionaron con el PR #14; las de OpenMP en `Sources/atemporal.F90` y `Sources/movil_temp.F90` están en el PR de la rama `fix/openmp-carreras`.

### Corregido
- **`Sources/area_espacial.F90`: número de municipios del inventario.** `nm=2458` era fijo, pero siete de los diez
  archivos de `emis/area` (`INH3`, `INOx`, `ISO2`, `IVOC`, `ICO_`, `IPM10`, `IPM25`) tienen 2 463 municipios y tres
  (`ICO2`, `IBC_`, `imet_`) tienen 2 458. Ahora se cuentan las filas de cada archivo (`nmk(k)`, función `cuenta_mun`),
  `iem` y `emiss` se reservan con el máximo y cada fila se lee como texto con una coma final. Con la lectura anterior
  la fila con el último campo vacío (07120 a 07124) consumía la línea siguiente: 07121, 07123, 08001, 32057 y 32058 no se
  leían, y 07120, 07122 y 07124 recibían valores de otras filas (7, 7 y 8 Mg espurios). Los tres archivos de 2 458
  filas se leen igual que antes.
- **`Sources/area_espacial.F90`: primera fila de `gri_pob.csv`.** `lee_file` saltaba siempre una línea después de la
  cabecera y `nl=cuenta_linea-1` suponía dos líneas de cabecera. Con una sola cabecera (`centro`, `colima`, `mexico`,
  `bajio`, `ecaim`, `ecaim3`, `queretaro`, `guadalajara`, `monterrey`, `cdjuarez`, `tijuana`, `mexicali` y los archivos
  de la fase 3) se perdía la primera fila de datos. Ahora la segunda línea se lee como texto y se trata como dato si sus dos
  primeros campos son enteros (GRIDCODE y municipio) o como segunda cabecera si no (`bajio3`, `ecacor`, `jalisco`,
  `mexico9`, `monterrey3`, `nuevoleon`). Los otros archivos leídos por `lee_file` (`bosque`, `agricola`, `aeropuerto`,
  `centrales`, `puertos`, `ffcc`, `gri_ter`, `gri_pav`) tienen una sola cabecera en todos los dominios del repositorio y no se ven afectados.
- **`gri_pob.csv` con campos vacíos.** Las filas de `gri_pob` se leen como texto con una coma final y los campos vacíos
  (p. ej. `Furb` en `,,`) quedan en 0. Antes `fp1`, `fp2` o `fp3` quedaban sin asignar; también quedan en 0 `GRIDCODE` y
  municipio de una fila sin esos campos (p. ej. la línea final `,,,,,18354083,...` de `queretaro/gri_pob.csv`).
- **`Sources/t_puntal.F90`: huso 5.** `point_temp_distribution` solo asignaba `emis` para los husos 6, 7 y 8; las celdas
  con huso 5 (Quintana Roo) quedaban sin inicializar. Se agrega el caso 5 con el perfil `hEST`, que ya se construía.
  Los husos 6, 7 y 8 no cambian.

**Cambia la salida.** En `area_espacial` cambian los municipios que antes se leían mal (07120 a 07124, 08001, 32057,
32058) y el primer GRIDCODE de cada `gri_pob.csv` de una sola cabecera. En la prueba de regresión de `colima` (referencia
hecha con 4.1) cambia una celda (j=0, i=97, municipio 16014) y la referencia debe regenerarse. `monterrey3` no cambia.
En `t_puntal` solo cambian las celdas con huso 5.

- **Carreras de datos de OpenMP en `Sources/atemporal.F90` y `Sources/movil_temp.F90`.** Solo afectaban a las
  compilaciones con `./configure --enable-parallel` (`-fopenmp`); en la compilación serial no hay carrera. Con OpenMP
  la misma corrida podía dar salidas distintas. El resultado serial, que es el que queda, no cambia.
  - `area_temp_distribution` (`atemporal.F90`): la primera sección multiplicaba `mes` por `fweek` mientras las
    secciones de PM2.5 y VOC leían `mes`. Ahora `mes=mes*fweek` se hace antes de abrir las secciones. Afectaba a
    `TAPM2_2018.csv` y `TAVOC_2018.csv` (las secciones de PM2.5 y VOC podían usar `mes` sin multiplicar).
  - `area_temporal_storing` (`atemporal.F90`): `suma` era compartida entre las tres secciones; ahora es privada. El
    último archivo se cierra dentro de su sección (`iun` es privado y no tiene valor al salir de la región).
  - `mobile_temporal_storing` (`movil_temp.F90`): `suma`, `j` y `k` eran compartidas entre las tres secciones
    (las secciones de PM2.5 y VOC reasignaban `k` mientras la primera recorría sus contaminantes); ahora son
    privadas. Se pueden escribir o perder filas de `TM*.csv` según la corrida.
  El orden de las operaciones de punto flotante no cambia. Sin cambio en la compilación serial ni donde la
  carrera no ocurría.

### Pendiente (no se corrige en este cambio)
- Con `--enable-parallel` la cadena completa sigue sin ser idéntica a la serial por otras regiones OpenMP:
  `lee_emis` en `g_emis2.F90` (tres secciones acumulan en `eft`; `rdum` compartida), `voc_agregation` en
  `agg_mod.F90` y `calculos` en `e_pm25_mod.F90`. Además `f_anual.F90` (Panual.exe) no compila con `-fopenmp`
  porque tiene directivas `!$omp section` y `!$omp end parallel ...` sin la directiva de apertura.

### Agregado
- **`Sources/movil_temp.F90`: opción `MOVIL_LUNES_DOMI` para el perfil del lunes (apagada por omisión).** En
  `crea_perfil`, la condición `daytype.ge.2 .or. daytype.le.6` de la rama de las primeras horas del día de salida
  (`m+l>hday`, horas locales 18 a 24 del día anterior) es siempre verdadera: el lunes recibía el perfil gridded de
  domingo (`temporal_domi.nc`) y se sobrescribía con el de entre semana, de modo que `temporal_domi.nc` nunca se usaba.
  Con la variable de entorno `MOVIL_LUNES_DOMI` cuyo primer carácter sea `1`, `T`, `t`, `S`, `s`, `Y` o `y`, el lunes usa
  `temporal_domi.nc` en esas horas (el resultado es el del PR #13). Sin definir, vacía o con cualquier otro valor
  (`0`, `F`, `N`, `no`...) no cambia ningún resultado: las salidas `TM*.csv` son idénticas byte a byte a las de antes.
  El log de `Mtemporal.exe` imprime el estado de la opción.
  Solo afecta a las celdas con perfil gridded (`temporal_*.nc`) y al tramo domingo 18:00 a 24:00 hora local (columnas 1
  a 7 del lunes UTC; 1 a 6 con horario de verano); el resto del lunes y las celdas sin perfil gridded no cambian.
  Con los domingos en `day_type` 6 (`crea_anio_csv`) todo el domingo usa el perfil de entre semana, por lo que al
  activarla el domingo queda híbrido (perfil de entre semana hasta las 17:00 y de domingo por la noche); conviene
  activarla con los domingos en 7 o después de evaluar la calidad del aire.
  Uso: `export MOVIL_LUNES_DOMI=1` antes de correr `emis_2018.sh`. En `emis_2018.sh` hay una línea comentada.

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
