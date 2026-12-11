-- =====================================================================
--  Ejercicio 3.4 · 3 consultas analiticas sobre el almacen sismico (datawarehouse)
-- =====================================================================

-- 1. Dimension Zona (dim_zonas): Impacto sismico y ranking por entidad federativa
--    Agrupa por nom_ent y pobtot, calcula total de sismos imputados, magnitud maxima,
--    promedio de poblacion afectada vs suma acumulada de impacto economico y DENSE_RANK.
SELECT z.nom_ent                                        AS entidad,
       z.pobtot                                         AS poblacion_censo,
       COUNT(*)                                         AS sismos_en_hechos,
       ROUND(AVG(s.magnitud)::numeric, 2)               AS magnitud_promedio,
       MAX(s.magnitud)                                  AS magnitud_maxima,
       SUM(f.poblacion_afectada)                        AS suma_pob_afectada_tablero,
       ROUND(AVG(f.poblacion_afectada)::numeric, 0)     AS prom_pob_afectada_por_sismo,
       ROUND(SUM(f.impacto_economico)::numeric, 2)      AS impacto_economico_total,
       DENSE_RANK() OVER (ORDER BY COUNT(*) DESC)       AS ranking_frecuencia,
       ROUND(
           100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
           2
       )                                                AS pct_sismos_nacionales
  FROM fact_impacto_sismos_imputed f
  JOIN dim_zonas  z ON z.id_zonas  = f.id_zonas
  JOIN dim_sismos s ON s.id_sismo  = f.id_sismo
 GROUP BY z.nom_ent, z.pobtot
 ORDER BY ranking_frecuencia, entidad
 LIMIT 15;

-- 2. Dimension Tiempo (dim_tiempo): Serie anual (2015-2025) con acumulado y variacion interanual
--    Agrupa por anio, calcula conteo de sismos, impacto anual, acumulado movil y LAG.
WITH por_anio AS (
    SELECT t.anio,
           COUNT(*)                                    AS total_sismos,
           COUNT(*) FILTER (WHERE s.magnitud >= 5.0)   AS sismos_m5_mas,
           MAX(s.magnitud)                             AS magnitud_maxima,
           ROUND(SUM(f.impacto_economico)::numeric, 2) AS impacto_economico_anual
      FROM fact_impacto_sismos_imputed f
      JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
      JOIN dim_sismos s ON s.id_sismo  = f.id_sismo
     WHERE t.anio BETWEEN 2015 AND 2025
     GROUP BY t.anio
)
SELECT anio,
       total_sismos,
       sismos_m5_mas,
       magnitud_maxima,
       impacto_economico_anual,
       SUM(total_sismos) OVER (ORDER BY anio) AS acumulado_sismos_2015_2025,
       total_sismos - LAG(total_sismos) OVER (ORDER BY anio) AS variacion_vs_anio_anterior
  FROM por_anio
 ORDER BY anio;

-- 3. Dimension Economia + Sismos: Top entidades por impacto economico vs produccion bruta (dim_economia)
--    y comparacion de cobertura entre dim_sismos (319,592) y fact_impacto_sismos_imputed (196,576)
SELECT e.nombre_entidad,
       ROUND(e.produccion_bruta_total::numeric, 2)     AS produccion_bruta_inegi,
       COUNT(*)                                        AS sismos_registrados,
       ROUND(SUM(f.impacto_economico)::numeric, 2)     AS impacto_acumulado,
       ROUND(AVG(f.indice_zscore)::numeric, 4)         AS zscore_promedio,
       ROW_NUMBER() OVER (
           ORDER BY SUM(f.impacto_economico) DESC
       )                                               AS posicion_impacto,
       ROUND(
           SUM(SUM(f.impacto_economico)) OVER (
               ORDER BY SUM(f.impacto_economico) DESC
           )::numeric,
           2
       )                                               AS impacto_economico_acumulado_pareto
  FROM fact_impacto_sismos_imputed f
  JOIN dim_economia e ON e.id_economia = f.id_economia
 GROUP BY e.nombre_entidad, e.produccion_bruta_total
 ORDER BY posicion_impacto
 LIMIT 12;

-- Consulta de control: cuantos sismos de dim_sismos NO aparecen en fact_impacto_sismos_imputed
SELECT (SELECT COUNT(*) FROM dim_sismos)                  AS total_dim_sismos,
       (SELECT COUNT(*) FROM fact_impacto_sismos_imputed) AS total_fact_imputado,
       (SELECT COUNT(*) FROM dim_sismos s
         WHERE NOT EXISTS (
               SELECT 1 FROM fact_impacto_sismos_imputed f WHERE f.id_sismo = s.id_sismo
         ))                                               AS sismos_excluidos_del_fact;
