-- 08 · Agrupacion (GROUP BY con HAVING vs WHERE)
-- Pregunta: En el periodo 27/1 (filtro WHERE), ¿que materias tienen mas de una oferta registrada (filtro HAVING)?
SELECT o.materia,
       m.nombre,
       COUNT(*)                  AS ofertas_en_27_1,
       COUNT(DISTINCT o.grupo)   AS grupos_distintos
  FROM oferta o
  JOIN materia m ON m.clave = o.materia
 WHERE o.periodo = '27/1'
 GROUP BY o.materia, m.nombre
HAVING COUNT(*) > 1
 ORDER BY ofertas_en_27_1 DESC, o.materia;
