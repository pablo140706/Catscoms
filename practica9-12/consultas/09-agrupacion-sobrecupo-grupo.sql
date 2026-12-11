-- 09 · Agrupacion (GROUP BY con HAVING en cupos)
-- Pregunta: ¿Que grupos y periodos tienen un total acumulado de inscritos estrictamente mayor que su cupo total?
SELECT c.periodo,
       c.grupo,
       SUM(c.cupo)                  AS cupo_total,
       SUM(c.inscritos)             AS inscritos_total,
       SUM(c.inscritos - c.cupo)    AS sobrecupo_neto
  FROM cupo c
 GROUP BY c.periodo, c.grupo
HAVING SUM(c.inscritos) > SUM(c.cupo)
 ORDER BY c.periodo, c.grupo;
