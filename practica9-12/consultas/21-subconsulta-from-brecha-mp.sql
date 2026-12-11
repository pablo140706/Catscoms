-- 21 · Subconsultas en FROM (tabla derivada: profesor contra promedio de su grupo)
-- Pregunta: En 27/1, ¿cuanto difiere la calidad de cada profesor respecto al promedio de calidad de su propio grupo?
SELECT o.grupo,
       m.clave,
       p.nombre,
       p.mp_calidad,
       g.prom_grupo,
       ROUND(p.mp_calidad - g.prom_grupo, 2) AS dif_vs_grupo
  FROM oferta o
  JOIN profesor p ON p.id = o.profesor
  JOIN materia m  ON m.clave = o.materia
  JOIN (
       SELECT o2.grupo,
              ROUND(AVG(p2.mp_calidad), 2) AS prom_grupo
         FROM oferta o2
         JOIN profesor p2 ON p2.id = o2.profesor
        WHERE o2.periodo = '27/1'
        GROUP BY o2.grupo
  ) g ON g.grupo = o.grupo
 WHERE o.periodo = '27/1'
 ORDER BY o.grupo, dif_vs_grupo DESC NULLS LAST, p.nombre;
