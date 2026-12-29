#!/usr/bin/env python3
"""Compara dos NetCDF variable por variable con tolerancia relativa.
Uso: compara_nc.py referencia.nc nuevo.nc [tol]   (requiere netCDF4 y numpy)"""
import sys
import numpy as np
from netCDF4 import Dataset

ref, new = sys.argv[1], sys.argv[2]
tol = float(sys.argv[3]) if len(sys.argv) > 3 else 1e-6
a, b = Dataset(ref), Dataset(new)
ok = True
for nombre in sorted(set(a.variables) | set(b.variables)):
    if nombre == "Times":
        continue
    if nombre not in a.variables or nombre not in b.variables:
        print(f"{nombre}: solo existe en uno de los archivos"); ok = False; continue
    x, y = a[nombre][:], b[nombre][:]
    if x.shape != y.shape:
        print(f"{nombre}: dimensiones {x.shape} vs {y.shape}"); ok = False; continue
    if x.dtype.kind in "fc":
        x, y = np.asarray(x, float), np.asarray(y, float)
        den = np.maximum(np.abs(x), np.finfo(float).tiny)
        err = np.nanmax(np.abs(x - y) / den) if x.size else 0.0
        if err > tol:
            i = np.unravel_index(np.nanargmax(np.abs(x - y) / den), x.shape)
            print(f"{nombre}: error relativo max {err:.3e} en {i} ({x[i]} vs {y[i]})"); ok = False
    elif not np.array_equal(x, y):
        print(f"{nombre}: valores distintos"); ok = False
sys.exit(0 if ok else 1)
