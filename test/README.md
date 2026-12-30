# Pruebas de regresion

Comprueban que un cambio en el codigo no altera los `wrfchemi` producidos.

```bash
bash test/regresion.sh --genera   # 1 vez, con el codigo validado: crea test/referencia/<dominio>/
bash test/regresion.sh            # despues de cada cambio: compara contra la referencia
```

Por omision usa el dominio `colima`, los mecanismos `radm2` y `saprc07` y el dia 2018-10-31.
Se cambian con variables de entorno, p. ej. `DOMINIO=monterrey bash test/regresion.sh`
(Monterrey incluye fuentes puntuales; `colima` tiene pocas).

## Requisitos
- Haber ejecutado `./configure` (el script compila con `make` y `make install`).
- Un comparador: `nccmp`, o un `python3` con `netCDF4` y `numpy` (`python3 -m pip install netCDF4 numpy`;
  en macOS con conda, active el entorno que los tenga). El script avisa al inicio si no hay ninguno.
- Los enlaces `01_datos/chem/namelist.*` deben resolver. Si uno esta roto el script se detiene y lo indica.

## Que revisa
- Compara con `nccmp` si esta instalado; si no, con `test/compara_nc.py`.
- Tolerancia relativa `TOL=1e-6` (una fraccion). Con `nccmp` el script la convierte a porcentaje, que es lo que
  espera su opcion `-T`. En las fases de limpieza la salida debe ser identica.
- Un NaN en una posicion y un numero en la otra cuenta como diferencia; un archivo `wrfchemi` que esta en la salida
  nueva y no en la referencia se informa como `EXTRA` y tambien hace fallar la prueba.
- Cada corrida borra `inventario/<dominio>` y `test/salida/<dominio>`: no la use sobre un dominio cuya salida quiera conservar.
- Si un programa termina con `STOP` (sale con codigo 0 y pasaria inadvertido) o la corrida no genera
  `wrfchemi`, se detiene con un error y muestra el log.

## Codigo de salida
| Codigo | Significado |
|---|---|
| 0 | todos los archivos iguales |
| 1 | hay diferencias (`DIFIERE` o `FALTA`) |
| 2 | error: herramientas, enlaces, compilacion, corrida, referencia ausente o fallo del comparador |

## Referencia
- Se guarda en `test/referencia/<dominio>/` con su `MD5SUMS` (usa `md5sum`, o `md5` en macOS).
- No se sube a git: es binaria y depende del compilador. Regenerela si cambia de compilador o de maquina.
- Para comparar contra el codigo anterior, cree la referencia en un clon aparte en el commit anterior
  y copie `test/referencia/<dominio>` al clon donde va a comparar.
