-- 16 · Operaciones de conjuntos (EXCEPT e INTERSECT)
-- Pregunta: ¿Que materias se ofertaron en 27/1 pero NO en 26/2 (EXCEPT) y cuales se ofertaron en ambos (INTERSECT)?
SELECT 'Solo en 27/1 (EXCEPT)' AS conjunto, m.clave, m.nombre
  FROM materia m
 WHERE m.clave IN (
       SELECT materia FROM oferta WHERE periodo = '27/1'
       EXCEPT
       SELECT materia FROM oferta WHERE periodo = '26/2'
 )
UNION ALL
SELECT 'En ambos periodos (INTERSECT)' AS conjunto, m.clave, m.nombre
  FROM materia m
 WHERE m.clave IN (
       SELECT materia FROM oferta WHERE periodo = '27/1'
       INTERSECT
       SELECT materia FROM oferta WHERE periodo = '26/2'
 )
 ORDER BY conjunto, clave;
