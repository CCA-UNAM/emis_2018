#!/bin/bash
#
#: Title       : modifica.sh
#: Date        : 09/10/2022
#: Author      : "Jose Agustin Garcia Reynoso" <agustin@atmosfera.unam.mx>
#: Version     : 1.1  29/12/2026 Municipios desde municipio.txt, ANIO configurable,
#:                                 se corrige el borrado de archivos de salida
#:               1.0  09/10/2022 Modificacion de inventario de emisiones
#: Description : Escala las emisiones moviles y de area de los municipios
#:               listados en municipio.txt (ZM de Toluca) para generar
#:               escenarios de control. Los archivos originales no se modifican.
#: Uso         : ./modifica.sh            (usa ANIO=2018)
#:               ANIO=2016 ./modifica.sh
#: Salidas     : tol_base_movil.csv  Escenario 1 (caso base ajustado), moviles
#:               tol_escII.csv       Escenario 2 (sobre el caso base), moviles
#:               tol_base_IVOC.csv tol_base_ISO2.csv tol_base_ICO.csv  area
set -euo pipefail
cd "$(dirname "$0")"
ANIO=${ANIO:-2018}
DATOS=../01_datos/emis
# Claves de municipio (primera columna de municipio.txt, sin encabezado)
MUNS=$(awk 'NR>1 && $1 ~ /^[0-9]+$/ {printf "%s%s", sep, $1; sep=","}' municipio.txt)
[ -n "$MUNS" ] || { echo "ERROR: municipio.txt no tiene claves"; exit 1; }
echo "------"
echo "   Directorio: $PWD   Inventario: $ANIO"
echo "   Municipios: $MUNS"

# Borra salidas anteriores
rm -f tol_base_movil.csv tol_escII.csv tol_base_IVOC.csv tol_base_ISO2.csv tol_base_ICO.csv

existe() { [ -f "$1" ] || { echo "ERROR: no existe $1"; exit 1; }; }

# ---------- Fuentes moviles ----------
# Columnas: 1 CVEMUN 2 SCC 3 VOC 4 CO 5 NO 6 NO2 7 NH3 8 PM10 9 PM25 10 CN 11 CO2 12 SO2 13 CH4 14 Categoria
# escala_movil ENTRADA SALIDA f3 f4 ... f13
escala_movil() {
  local ent=$1 sal=$2; shift 2
  existe "$ent"
  head -1 "$ent" > "$sal"
  awk -F, -v muns="$MUNS" -v f="$*" '
    BEGIN { n=split(muns,m,","); for(i=1;i<=n;i++) sel[m[i]]=1; split(f,fac," ") }
    NR>1 {
      if (($1+0) in sel) {
        printf("%s,%s,", $1, $2)
        for (c=3; c<=13; c++) printf("%f,", $c*fac[c-2])
        printf("%s\n", $NF)
      } else print $0
    }' "$ent" >> "$sal"
}

echo "   Escenario 1 fuentes moviles"
#              VOC  CO  NO NO2 NH3 PM10 PM25 CN CO2 SO2 CH4
escala_movil "$DATOS/movil/emiss_${ANIO}.csv" tol_base_movil.csv \
               2.4  4   1  1   1   5    5    1  1   10  1

echo "   Escenario 2 fuentes moviles (sobre el escenario 1)"
# Reducciones: VOC 20.8% CO 18.6% NOx 14.9% NO2 14.7% NH3 19.4% PM10 20.8%
#              PM2.5 20.1% CN 14.5% CO2 17.5% SO2 17.9% CH4 15.6%
#              VOC    CO     NO     NO2    NH3    PM10   PM25   CN     CO2    SO2    CH4
escala_movil tol_base_movil.csv tol_escII.csv \
               0.7921 0.8139 0.8506 0.8529 0.8060 0.7915 0.7988 0.8551 0.8253 0.8213 0.8435

# ---------- Fuentes de area ----------
# 3 lineas de encabezado; columna 3 = clave de municipio
escala_area() {  # ENTRADA SALIDA FACTOR
  existe "$1"
  head -3 "$1" > "$2"
  awk -F, -v muns="$MUNS" -v k="$3" '
    BEGIN { n=split(muns,m,","); for(i=1;i<=n;i++) sel[m[i]]=1 }
    NR>3 {
      if (($3+0) in sel) {
        printf("%s,%s,%s", $1, $2, $3)
        for (i=4; i<=NF; i++) printf(",%f", $i*k)
        printf("\n")
      } else print $0
    }' "$1" >> "$2"
}

echo "   Emisiones de VOC fuentes de area x2.4"
escala_area "$DATOS/area/IVOC_${ANIO}.csv" tol_base_IVOC.csv 2.4
echo "   Emisiones de SO2 fuentes de area x10"
escala_area "$DATOS/area/ISO2_${ANIO}.csv" tol_base_ISO2.csv 10
echo "   Emisiones de CO fuentes de area x4"
escala_area "$DATOS/area/ICO__${ANIO}.csv" tol_base_ICO.csv 4

echo "TERMINA"
