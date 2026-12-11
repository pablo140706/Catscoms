-- David Espinosa · 02 · Subconsulta correlacionada (EXISTS y NOT EXISTS)
-- Pregunta: En 27/1, ¿que profesores asesoran Trabajo Terminal (B801) sin impartir ninguna materia de ISC?
SELECT p.id, p.nombre
  FROM profesor p
 WHERE EXISTS (
       SELECT 1
         FROM oferta o
        WHERE o.profesor = p.id
          AND o.periodo = '27/1'
          AND o.materia = 'B801'
 )
   AND NOT EXISTS (
       SELECT 1
         FROM oferta o2
         JOIN materia m2 ON m2.clave = o2.materia
        WHERE o2.profesor = p.id
          AND o2.periodo = '27/1'
          AND m2.carrera = 'ISC'
 )
 ORDER BY p.nombre;
