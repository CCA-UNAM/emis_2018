#!/bin/bash
#
#: Title       : test/regresion.sh
#: Author      : "Jose Agustin Garcia Reynoso" <agustin@atmosfera.unam.mx>
#: Description : Prueba de regresion: corre emis_2018.sh en un dominio chico
#:               y compara los wrfchemi contra una salida de referencia.
#: Uso         : test/regresion.sh --genera   # crea/actualiza la referencia
#:               test/regresion.sh            # compara contra la referencia
#: Variables   : DOMINIO (colima), MECANISMOS ("radm2 saprc07"),
#:               MES (10), DIA (31), TOL (1e-6, tolerancia relativa)
set -euo pipefail

RAIZ=$(cd "$(dirname "$0")/.." && pwd)
DOMINIO=${DOMINIO:-colima}
MECANISMOS=${MECANISMOS:-"radm2 saprc07"}
MES=${MES:-10}
DIA=${DIA:-31}
TOL=${TOL:-1e-6}
REF="$RAIZ/test/referencia/$DOMINIO"
NUEVO="$RAIZ/test/salida/$DOMINIO"
MODO=compara
[ "${1:-}" = "--genera" ] && MODO=genera

cd "$RAIZ"
echo "== Compilando"
make -s > test/make.log 2>&1 && make -s install >> test/make.log 2>&1 \
  || { echo "ERROR al compilar, ver test/make.log"; exit 2; }

rm -rf "$NUEVO"; mkdir -p "$NUEVO"
for MECHA in $MECANISMOS; do
  echo "== Ejecutando $DOMINIO / $MECHA / 2018-$MES-$DIA"
  # Copia de emis_2018.sh con los parametros de la prueba
  sed -e "s/^dominio=.*/dominio=$DOMINIO/" \
      -e "s/^MECHA=.*/MECHA=$MECHA/" \
      -e "s/^mes=.*/mes=$MES/" \
      -e "s/^dia=.*/dia=$DIA/" \
      -e "s/^dia2=.*/dia2=$DIA/" \
      -e "s/^HacerArea=.*/HacerArea=1/" \
      emis_2018.sh > test/_corre.sh
  rm -rf "inventario/$DOMINIO"
  bash test/_corre.sh > "test/corrida_${MECHA}.log" 2>&1 \
    || { echo "ERROR en la corrida, ver test/corrida_${MECHA}.log"; exit 2; }
  mkdir -p "$NUEVO/$MECHA"
  mv inventario/"$DOMINIO"/wrfchemi* "$NUEVO/$MECHA/"
done
rm -f test/_corre.sh

if [ $MODO = genera ]; then
  rm -rf "$REF"; mkdir -p "$(dirname "$REF")"
  cp -r "$NUEVO" "$REF"
  ( cd "$REF" && find . -type f -exec md5sum {} + | sort -k2 > MD5SUMS )
  echo "== Referencia guardada en test/referencia/$DOMINIO"
  exit 0
fi

[ -d "$REF" ] || { echo "No hay referencia. Ejecute: test/regresion.sh --genera"; exit 2; }

compara() {  # $1 referencia  $2 nuevo
  if command -v nccmp >/dev/null; then
    # -d datos, -m metadatos, -T tolerancia relativa; se ignoran atributos de fecha de creacion
    nccmp -d -m -f -T "$TOL" -x Times "$1" "$2"
  else
    python3 "$RAIZ/test/compara_nc.py" "$1" "$2" "$TOL"
  fi
}

FALLOS=0; TOTAL=0
while IFS= read -r ref; do
  rel=${ref#"$REF"/}; TOTAL=$((TOTAL+1))
  if [ ! -f "$NUEVO/$rel" ]; then
    echo "FALTA   $rel"; FALLOS=$((FALLOS+1)); continue
  fi
  if compara "$ref" "$NUEVO/$rel" > "$NUEVO/${rel//\//_}.diff" 2>&1; then
    echo "OK      $rel"
  else
    echo "DIFIERE $rel  (ver test/salida/$DOMINIO/${rel//\//_}.diff)"
    FALLOS=$((FALLOS+1))
  fi
done < <(find "$REF" -type f -name 'wrfchemi*' | sort)

echo "== $((TOTAL-FALLOS))/$TOTAL archivos iguales (tolerancia $TOL)"
[ $FALLOS -eq 0 ]
