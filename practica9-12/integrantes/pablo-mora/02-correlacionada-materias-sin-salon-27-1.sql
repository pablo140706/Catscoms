-- Pablo Mora · 02 · Subconsulta correlacionada (EXISTS)
-- Pregunta: ¿Que carreras tienen al menos una oferta en 27/1 sin salon asignado?
SELECT c.codigo, c.nombre
  FROM carrera c
 WHERE EXISTS (
       SELECT 1
         FROM materia m
         JOIN oferta o ON o.materia = m.clave
        WHERE m.carrera = c.codigo
          AND o.periodo = '27/1'
          AND o.salon IS NULL
 )
 ORDER BY c.codigo;
