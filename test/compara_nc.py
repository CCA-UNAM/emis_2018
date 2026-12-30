#!/usr/bin/env python3
"""Compara dos NetCDF variable por variable con tolerancia relativa.

Uso: compara_nc.py referencia.nc nuevo.nc [tol]      (requiere netCDF4 y numpy)
Codigos de salida: 0 iguales | 1 hay diferencias | 2 error (falta un modulo,
archivo ilegible, argumentos incorrectos)

Criterio por variable numerica: |x - y| / max(|x|, tiny) <= tol en cada celda.
Dos valores identicos (incluidos inf) cuentan como iguales; un NaN solo es igual a
otro NaN en la misma posicion (un NaN en un lado y un numero en el otro es diferencia).
"""
import sys

try:
    import numpy as np
except ImportError as e:
    print(f"ERROR: falta un modulo de Python ({e}). Use un python3 con netCDF4 y numpy.",
          file=sys.stderr)
    sys.exit(2)


def compara_variable(nombre, x, y, tol):
    """Devuelve una lista de mensajes de diferencia (vacia si x e y son iguales)."""
    x, y = np.asarray(x), np.asarray(y)
    if x.shape != y.shape:
        return [f"{nombre}: dimensiones {x.shape} vs {y.shape}"]
    if x.dtype.kind not in "fc":
        return [] if np.array_equal(x, y) else [f"{nombre}: valores distintos"]
    x, y = np.asarray(x, float), np.asarray(y, float)
    nx, ny = np.isnan(x), np.isnan(y)
    if (nx != ny).any():
        return [f"{nombre}: NaN en posiciones distintas ({int((nx != ny).sum())} celdas)"]
    m = ~nx                          # celdas comparables (ambas no NaN)
    if not m.any():
        return []
    xm, ym = x[m], y[m]
    with np.errstate(invalid="ignore"):
        den = np.maximum(np.abs(xm), np.finfo(float).tiny)
        rel = np.where(xm == ym, 0.0, np.abs(xm - ym) / den)
    rel = np.where(np.isnan(rel), np.inf, rel)   # inf - inf con distinto signo, etc.
    err = rel.max()
    if err > tol:
        k = int(np.argmax(rel))
        i = np.unravel_index(np.flatnonzero(m)[k], x.shape)
        return [f"{nombre}: error relativo max {err:.3e} en {i} ({x[i]} vs {y[i]})"]
    return []


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    ref, new = sys.argv[1], sys.argv[2]
    tol = float(sys.argv[3]) if len(sys.argv) > 3 else 1e-6
    try:
        from netCDF4 import Dataset
    except ImportError as e:
        print(f"ERROR: falta un modulo de Python ({e}). Use un python3 con netCDF4 y numpy.",
              file=sys.stderr)
        return 2
    a, b = Dataset(ref), Dataset(new)
    ok = True
    for nombre in sorted(set(a.variables) | set(b.variables)):
        if nombre == "Times":
            continue
        if nombre not in a.variables or nombre not in b.variables:
            print(f"{nombre}: solo existe en uno de los archivos")
            ok = False
            continue
        for msg in compara_variable(nombre, a[nombre][:], b[nombre][:], tol):
            print(msg)
            ok = False
    return 0 if ok else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:  # cualquier fallo del comparador es un error (2), no una diferencia (1)
        print(f"ERROR: {type(e).__name__}: {e}", file=sys.stderr)
        sys.exit(2)
