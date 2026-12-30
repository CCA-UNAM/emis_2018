#!/bin/bash
#
#: Title       : test/regresion.sh
#: Author      : "Jose Agustin Garcia Reynoso" <agustin@atmosfera.unam.mx>
#: Version     : 1.4  29/12/2026 Mueve a test/respaldo/ lo que haya en inventario/<dominio> en lugar de
#:                                borrarlo; fija AQM_SELECT=0 (WRF) en la corrida de prueba; el script de
#:                                corrida es emis_2018.sh por omision (SCRIPT=emis_2025.sh para otro)
#:               1.2  29/12/2026 Toma del script (SCRIPT) el mes, el dia y el anio por omision
#:               1.1  29/12/2026 Revisa herramientas, enlaces de chem/ y STOP en los logs;
#:                                distingue diferencias (1) de errores (2); md5 en macOS;
#:                                nccmp -T en porcentaje; detecta archivos extra
#: Description : Prueba de regresion: corre emis_2018.sh en un dominio y compara
#:               los wrfchemi contra una salida de referencia.
#: Uso         : bash test/regresion.sh --genera   # crea/actualiza la referencia
#:               bash test/regresion.sh            # compara contra la referencia
#: Variables   : SCRIPT (emis_2018.sh), DOMINIO (colima), MES, DIA, ANIO (por omision, los de SCRIPT),
#:               MECANISMOS ("radm2 saprc07"), TOL (1e-6, tolerancia relativa)
#: Salida      : 0 todo igual | 1 hay diferencias | 2 error (herramientas, enlaces,
#:               compilacion, corrida o referencia ausente)
set -euo pipefail

RAIZ=$(cd "$(dirname "$0")/.." && pwd)
error() { echo "ERROR: $*" >&2; exit 2; }

# Script de corrida: emis_2018.sh (otro: SCRIPT=emis_2025.sh)
SCRIPT=${SCRIPT:-emis_2018.sh}
[ -f "$RAIZ/$SCRIPT" ] || error "no existe $SCRIPT"
# primer valor asignado en el script: valor <variable> <patron del valor>
valor() { sed -n "s/^$1=\($2\).*/\1/p" "$RAIZ/$SCRIPT" | head -1; }
DOMINIO=${DOMINIO:-colima}   # dominio chico; el de $SCRIPT (centro) es muy grande para una prueba
MES=${MES:-$(valor mes '[0-9][0-9]*')}
DIA=${DIA:-$(valor dia '[0-9][0-9]*')}
ANIO=${ANIO:-$(valor nyear '[0-9][0-9]*')}
MECANISMOS=${MECANISMOS:-"radm2 saprc07"}
TOL=${TOL:-1e-6}
for v in DOMINIO MES DIA ANIO; do
  [ -n "${!v}" ] || error "no pude leer $v de $SCRIPT; indiquelo con $v=..."
done
REF="$RAIZ/test/referencia/$DOMINIO"
NUEVO="$RAIZ/test/salida/$DOMINIO"
MODO=compara
case "${1:-}" in
  --genera) MODO=genera ;;
  "")       ;;
  *)        error "opcion desconocida: $1 (use --genera)" ;;
esac

cd "$RAIZ"

# ---------- Comprobaciones previas: fallan rapido y con un mensaje claro ----------
[ -f Makefile ] || error "no hay Makefile: ejecute primero ./configure"

# Los enlaces 01_datos/chem/namelist.* deben resolver (un enlace roto hace que
# emiss.exe termine con STOP, que sale con codigo 0 y pasa inadvertido).
for f in 01_datos/chem/namelist.*; do
  [ -e "$f" ] || error "enlace roto o ausente: $f -> $(readlink "$f" 2>/dev/null || echo '?')
       Corrijalo, por ejemplo: ln -sf namelist.radm_1 01_datos/chem/namelist.radm"
done

COMPARADOR=
if [ "$MODO" = compara ]; then
  [ -d "$REF" ] || error "no hay referencia en test/referencia/$DOMINIO. Ejecute: bash test/regresion.sh --genera"
  if command -v nccmp >/dev/null 2>&1; then
    COMPARADOR=nccmp
  elif python3 -c "import netCDF4, numpy" >/dev/null 2>&1; then
    COMPARADOR=python
  else
    error "no hay nccmp ni un python3 con netCDF4 y numpy (python3 = $(command -v python3 || echo 'no encontrado')).
       Active un entorno que los tenga (por ejemplo: conda activate curso) o ejecute:
       python3 -m pip install netCDF4 numpy"
  fi
  echo "== Comparador: $COMPARADOR"
  # nccmp -T es tolerancia relativa en PORCENTAJE; TOL es una fraccion (como en compara_nc.py)
  TOL_PCT=$(awk -v t="$TOL" 'BEGIN{printf "%.12g", t*100}')
fi

# ---------- Compilacion ----------
echo "== Compilando"
make -s > test/make.log 2>&1 && make -s install >> test/make.log 2>&1 \
  || error "fallo la compilacion, ver test/make.log"

# ---------- Corridas ----------
DIA2=$(printf "%02d" $((10#$DIA)))
rm -rf "$NUEVO"; mkdir -p "$NUEVO"
for MECHA in $MECANISMOS; do
  echo "== Ejecutando $DOMINIO / $MECHA / $ANIO-$MES-$DIA ($SCRIPT)"
  # Copia de $SCRIPT con los parametros de la prueba
  sed -e "s/^dominio=.*/dominio=$DOMINIO/" \
      -e "s/^MECHA=.*/MECHA=$MECHA/" \
      -e "s/^mes=[0-9].*/mes=$MES/" \
      -e "s/^dia=[0-9].*/dia=$DIA/" \
      -e "s/^dia2=[0-9].*/dia2=$DIA/" \
      -e "s/^HacerArea=.*/HacerArea=1/" \
      -e "s/^AQM_SELECT=.*/AQM_SELECT=0/" \
      "$RAIZ/$SCRIPT" > test/_corre.sh
  # No borra salidas previas: si hay algo en inventario/$DOMINIO (p. ej. un wrfchemi real),
  # lo mueve a test/respaldo/ antes de correr.
  if [ -d "inventario/$DOMINIO" ] && [ -n "$(ls -A "inventario/$DOMINIO" 2>/dev/null)" ]; then
    RESP="test/respaldo/${DOMINIO}_$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$RESP"
    mv "inventario/$DOMINIO"/* "$RESP"/
    echo "aviso: habia salidas en inventario/$DOMINIO; se movieron a $RESP"
  fi
  bash test/_corre.sh > "test/corrida_${MECHA}.log" 2>&1 \
    || error "la corrida fallo, ver test/corrida_${MECHA}.log"

  # STOP con texto sale con codigo 0: se buscan en los logs de esta corrida
  if [ -d "tmp$DOMINIO" ]; then
    STOPS=$(find "tmp$DOMINIO" -maxdepth 1 -name '*.log' -newer test/_corre.sh \
              -exec grep -HE '^ *STOP' {} + 2>/dev/null || true)
    if [ -n "$STOPS" ]; then
      echo "ERROR: un programa termino con STOP:" >&2
      echo "$STOPS" >&2
      exit 2
    fi
  fi

  if ! ls "inventario/$DOMINIO"/wrfchemi* >/dev/null 2>&1; then
    echo "ERROR: la corrida no genero wrfchemi en inventario/$DOMINIO" >&2
    LOG=$(ls "tmp$DOMINIO/${MECHA}_${DIA2}.log" "tmp$DOMINIO/${MECHA}_${DIA}.log" 2>/dev/null | head -1 || true)
    if [ -n "$LOG" ]; then echo "--- ultimas lineas de $LOG:" >&2; tail -15 "$LOG" >&2; fi
    exit 2
  fi
  mkdir -p "$NUEVO/$MECHA"
  mv inventario/"$DOMINIO"/wrfchemi* "$NUEVO/$MECHA/"
done
rm -f test/_corre.sh

# ---------- Referencia ----------
if [ "$MODO" = genera ]; then
  rm -rf "$REF"; mkdir -p "$(dirname "$REF")"
  cp -r "$NUEVO" "$REF"
  if command -v md5sum >/dev/null 2>&1; then
    ( cd "$REF" && find . -type f ! -name MD5SUMS -exec md5sum {} + | sort -k2 > MD5SUMS )
  elif command -v md5 >/dev/null 2>&1; then   # macOS: md5 -r usa un espacio; md5sum, dos
    ( cd "$REF" && find . -type f ! -name MD5SUMS -exec md5 -r {} + | sed 's/^\([0-9a-f]*\) /\1  /' | sort -k2 > MD5SUMS )
  else
    echo "aviso: no hay md5sum ni md5; no se crea MD5SUMS"
  fi
  echo "== Referencia guardada en test/referencia/$DOMINIO"
  exit 0
fi

# ---------- Comparacion ----------
compara() {  # $1 referencia  $2 nuevo
  if [ "$COMPARADOR" = nccmp ]; then
    # -d datos, -m metadatos, -T tolerancia relativa en porcentaje; se ignora Times
    nccmp -d -m -f -T "$TOL_PCT" -x Times "$1" "$2"
  else
    python3 "$RAIZ/test/compara_nc.py" "$1" "$2" "$TOL"
  fi
}

DIF=0; ERR=0; EXTRA=0; TOTAL=0
while IFS= read -r ref; do
  rel=${ref#"$REF"/}; TOTAL=$((TOTAL+1))
  if [ ! -f "$NUEVO/$rel" ]; then
    echo "FALTA   $rel"; DIF=$((DIF+1)); continue
  fi
  salida="$NUEVO/${rel//\//_}.diff"
  rc=0
  compara "$ref" "$NUEVO/$rel" > "$salida" 2>&1 || rc=$?
  case $rc in
    0) echo "OK      $rel" ;;
    1) echo "DIFIERE $rel  (ver test/salida/$DOMINIO/$(basename "$salida"))"; DIF=$((DIF+1)) ;;
    *) echo "ERROR   $rel  el comparador fallo con codigo $rc (ver test/salida/$DOMINIO/$(basename "$salida"))"
       ERR=$((ERR+1)) ;;
  esac
done < <(find "$REF" -type f -name 'wrfchemi*' | sort)

# archivos que hay en la salida nueva y no en la referencia
while IFS= read -r nuevo; do
  rel=${nuevo#"$NUEVO"/}
  if [ ! -f "$REF/$rel" ]; then
    echo "EXTRA   $rel  (no esta en la referencia)"; EXTRA=$((EXTRA+1))
  fi
done < <(find "$NUEVO" -type f -name 'wrfchemi*' | sort)

[ "$TOTAL" -gt 0 ] || error "la referencia test/referencia/$DOMINIO no contiene archivos wrfchemi"
echo "== $((TOTAL-DIF-ERR))/$TOTAL archivos iguales (tolerancia $TOL)"
[ "$ERR" -eq 0 ] || exit 2
[ "$DIF" -eq 0 ] && [ "$EXTRA" -eq 0 ]
