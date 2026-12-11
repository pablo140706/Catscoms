#!/bin/bash
# =====================================================================
#  Parte 5 · Runner maestro sin interaccion
#  1. Recrea gestorix desde cero (vistas, indices, disparadores y SP)
#  2. Ejecuta las 27 consultas de Parte 3, las individuales y 21-40
#  3. Ejecuta las pruebas de Parte 2 y Parte 4 (termina != 0 si falla)
# =====================================================================
set -euo pipefail

SALIDA="/evidencias/salida-del-contenedor.txt"
mkdir -p /evidencias

{
  echo "======================================================================"
  echo "Gestorix · Practicas 9, 10, 11 y 12 · $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  echo "======================================================================"

  bash /recrear-base.sh

  echo
  echo "======================================================================"
  echo "PARTE 3 · CONSULTAS SQL SOBRE GESTORIX (27 CONSULTAS)"
  echo "======================================================================"
  for f in /consultas/[0-9][0-9]-*.sql; do
    echo
    echo "----------------------------------------------------------------------"
    sed -n '/^--/!q; s/^-- \{0,1\}//p' "$f"
    echo "----------------------------------------------------------------------"
    psql -X -v ON_ERROR_STOP=1 -P null=null -P footer=on -q -f "$f"
  done

  echo
  echo "======================================================================"
  echo "PARTE 3 · CONSULTAS INDIVIDUALES POR INTEGRANTE"
  echo "======================================================================"
  for f in /integrantes/*/[0-9][0-9]-*.sql; do
    [ -e "$f" ] || continue
    echo
    echo "----------------------------------------------------------------------"
    sed -n '/^--/!q; s/^-- \{0,1\}//p' "$f"
    echo "----------------------------------------------------------------------"
    psql -X -v ON_ERROR_STOP=1 -P null=null -P footer=on -q -f "$f"
  done

  echo
  echo "======================================================================"
  echo "PARTE 3.2 · UNIVERSIDAD_AVANZADA (PREGUNTAS 21-40)"
  echo "======================================================================"
  psql -X -v ON_ERROR_STOP=1 --dbname=postgres -c "DROP DATABASE IF EXISTS universidad_avanzada_copia WITH (FORCE);" > /dev/null
  psql -X -v ON_ERROR_STOP=1 --dbname=postgres -f /universidad/DDL_PostgreSQL.sql > /dev/null
  psql -X -v ON_ERROR_STOP=1 --dbname=universidad_avanzada -f /universidad/DML_ANSISQL.sql > /dev/null
  psql -X -v ON_ERROR_STOP=1 --dbname=universidad_avanzada -P null=null -P footer=on -f /cuestionario-21-40.sql

  echo
  echo "======================================================================"
  echo "PARTE 4.1 · PRUEBA DE TRIGGERS EN COPIA DE UNIVERSIDAD_AVANZADA"
  echo "======================================================================"
  psql -X -v ON_ERROR_STOP=1 --dbname=postgres -c "CREATE DATABASE universidad_avanzada_copia TEMPLATE universidad_avanzada;" > /dev/null
  psql -X -v ON_ERROR_STOP=1 --dbname=universidad_avanzada_copia -P null=null -P footer=on -f /pruebas/01-triggers-universidad.sql

  echo
  echo "======================================================================"
  echo "PARTE 2 & 4 · PRUEBAS EN GESTORIX (VISTAS, LOTE, RENDIMIENTO, TRIGGERS, SP)"
  echo "======================================================================"
  for f in /pruebas/00-*.sql /pruebas/02-*.sql /pruebas/03-*.sql /pruebas/04-*.sql /pruebas/05-*.sql; do
    [ -e "$f" ] || continue
    echo
    echo "----------------------------------------------------------------------"
    echo "Ejecutando prueba: $(basename "$f")"
    echo "----------------------------------------------------------------------"
    psql -X -v ON_ERROR_STOP=1 -P null=null -P footer=on -f "$f"
  done

  echo
  echo "======================================================================"
  echo "Todas las consultas y pruebas finalizaron con codigo 0."
  echo "======================================================================"
} 2>&1 | tee "$SALIDA"
