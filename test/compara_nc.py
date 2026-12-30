#!/usr/bin/env python3
"""Compara dos NetCDF variable por variable con tolerancia relativa.

Uso: compara_nc.py referencia.nc nuevo.nc [tol]      (requiere netCDF4 y numpy)
Codigos de salida: 0 iguales | 1 hay diferencias | 2 error (falta un modulo,
archivo ilegible, argumentos incorrectos)
"""
import sys

try:
    import numpy as np
    from netCDF4 import Dataset
except ImportError as e:
    print(f"ERROR: falta un modulo de Python ({e}). Use un python3 con netCDF4 y numpy.",
          file=sys.stderr)
    sys.exit(2)


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    ref, new = sys.argv[1], sys.argv[2]
    tol = float(sys.argv[3]) if len(sys.argv) > 3 else 1e-6
    a, b = Dataset(ref), Dataset(new)
    ok = True
    for nombre in sorted(set(a.variables) | set(b.variables)):
        if nombre == "Times":
            continue
        if nombre not in a.variables or nombre not in b.variables:
            print(f"{nombre}: solo existe en uno de los archivos")
            ok = False
            continue
        x, y = a[nombre][:], b[nombre][:]
        if x.shape != y.shape:
            print(f"{nombre}: dimensiones {x.shape} vs {y.shape}")
            ok = False
            continue
        if x.dtype.kind in "fc":
            x, y = np.asarray(x, float), np.asarray(y, float)
            den = np.maximum(np.abs(x), np.finfo(float).tiny)
            err = np.nanmax(np.abs(x - y) / den) if x.size else 0.0
            if err > tol:
                i = np.unravel_index(np.nanargmax(np.abs(x - y) / den), x.shape)
                print(f"{nombre}: error relativo max {err:.3e} en {i} ({x[i]} vs {y[i]})")
                ok = False
        elif not np.array_equal(x, y):
            print(f"{nombre}: valores distintos")
            ok = False
    return 0 if ok else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:  # cualquier fallo del comparador es un error (2), no una diferencia (1)
        print(f"ERROR: {type(e).__name__}: {e}", file=sys.stderr)
        sys.exit(2)
