#!/bin/bash
# =====================================================================
#  Ejercicio 2.1 · Recrear la base completa desde cero
# =====================================================================
set -euo pipefail

DB_TARGET="${PGDATABASE:-gestorix}"
INIT_DIR="${INIT_DIR:-/init}"
MIG_DIR="${MIG_DIR:-/migraciones}"

echo "== Recreando base de datos '$DB_TARGET' desde cero ($(date -u '+%Y-%m-%d %H:%M:%S UTC')) =="

psql -X -v ON_ERROR_STOP=1 --dbname=postgres -c "DROP DATABASE IF EXISTS \"$DB_TARGET\" WITH (FORCE);"
psql -X -v ON_ERROR_STOP=1 --dbname=postgres -c "CREATE DATABASE \"$DB_TARGET\" WITH ENCODING 'UTF8' LC_COLLATE 'C' LC_CTYPE 'C' TEMPLATE template0;"

echo "== Cargando esquema plano y datos iniciales =="
psql -X -v ON_ERROR_STOP=1 --dbname="$DB_TARGET" -f "$INIT_DIR/00-horario-plano.sql"
psql -X -v ON_ERROR_STOP=1 --dbname="$DB_TARGET" -f "$INIT_DIR/01-horario-plano-datos.sql"

for f in "$MIG_DIR"/[0-9][0-9][0-9]-*.sql; do
    echo "== Aplicando migracion $(basename "$f") =="
    psql -X -v ON_ERROR_STOP=1 --dbname="$DB_TARGET" -f "$f"
done

echo "== Conteo de renglones por tabla =="
psql -X -v ON_ERROR_STOP=1 --dbname="$DB_TARGET" -P footer=off -c "
SELECT tabla, filas FROM (
    SELECT 1 AS ord, 'carrera' AS tabla, count(*) AS filas FROM carrera UNION ALL
    SELECT 2, 'periodo', count(*) FROM periodo UNION ALL
    SELECT 3, 'materia', count(*) FROM materia UNION ALL
    SELECT 4, 'seriacion', count(*) FROM seriacion UNION ALL
    SELECT 5, 'profesor', count(*) FROM profesor UNION ALL
    SELECT 6, 'bloque', count(*) FROM bloque UNION ALL
    SELECT 7, 'oferta', count(*) FROM oferta UNION ALL
    SELECT 8, 'sesion', count(*) FROM sesion UNION ALL
    SELECT 9, 'cupo', count(*) FROM cupo UNION ALL
    SELECT 10, 'cupo_historico', count(*) FROM cupo_historico UNION ALL
    SELECT 11, 'auditoria_cupo', count(*) FROM auditoria_cupo UNION ALL
    SELECT 12, 'registro_solicitud_100k', count(*) FROM registro_solicitud_100k UNION ALL
    SELECT 13, 'antes.horario_plano', count(*) FROM antes.horario_plano
) t
ORDER BY ord;"

echo "== Base recreada correctamente =="
