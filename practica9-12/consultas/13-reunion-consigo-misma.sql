-- 13 · Reunion (Self-join de una tabla consigo misma)
-- Pregunta: ¿Que pares distintos de profesores comparten exactamente el mismo periodo, grupo y materia (co-asesores)?
SELECT o1.periodo,
       o1.grupo,
       o1.materia,
       p1.nombre AS profesor_1,
       p2.nombre AS profesor_2
  FROM oferta o1
  JOIN oferta o2
    ON o1.periodo  = o2.periodo
   AND o1.grupo    = o2.grupo
   AND o1.materia  = o2.materia
   AND o1.profesor < o2.profesor
  JOIN profesor p1 ON p1.id = o1.profesor
  JOIN profesor p2 ON p2.id = o2.profesor
 ORDER BY o1.grupo, p1.nombre, p2.nombre;
