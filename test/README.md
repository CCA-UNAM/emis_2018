# Pruebas de regresión

Comprueban que un cambio en el código no altera los `wrfchemi` producidos.

```bash
test/regresion.sh --genera   # 1 vez, con el código validado (main): crea test/referencia/
test/regresion.sh            # después de cada cambio: compara contra la referencia
```

Por omisión usa el dominio `colima`, los mecanismos `radm2` y `saprc07` y el día 2018-10-31.
Se cambian con variables de entorno, p. ej. `DOMINIO=queretaro MECANISMOS=cbm05 test/regresion.sh`.

- Compara con `nccmp` si está instalado; si no, con `test/compara_nc.py` (netCDF4 + numpy).
- Tolerancia relativa `TOL=1e-6`. En las fases de limpieza 1 a 4 la salida debe ser idéntica.
- Código de salida: 0 = igual, 1 = hay diferencias, 2 = error de compilación o ejecución.
- La referencia se guarda en `test/referencia/` con su `MD5SUMS`; no se sube a git
  (es binaria y depende del compilador). Regénerela si cambia de compilador o de máquina.
