-- 25 · Consultas analiticas (expresion WITH / CTE)
-- Pregunta: Usando CTE, ¿cual es el porcentaje de ocupacion de cada grupo en 27/1 comparado con el promedio del periodo?
WITH resumen_grupo AS (
    SELECT c.grupo,
           SUM(c.cupo)      AS cupo_total,
           SUM(c.inscritos) AS inscritos_total,
           ROUND(100.0 * SUM(c.inscritos) / NULLIF(SUM(c.cupo), 0), 2) AS pct_ocupacion
      FROM cupo c
     WHERE c.periodo = '27/1'
     GROUP BY c.grupo
),
promedio_periodo AS (
    SELECT ROUND(AVG(pct_ocupacion), 2) AS pct_promedio
      FROM resumen_grupo
)
SELECT r.grupo,
       r.cupo_total,
       r.inscritos_total,
       r.pct_ocupacion,
       p.pct_promedio,
       ROUND(r.pct_ocupacion - p.pct_promedio, 2) AS dif_vs_promedio
  FROM resumen_grupo r
 CROSS JOIN promedio_periodo p
 ORDER BY r.pct_ocupacion DESC, r.grupo;
