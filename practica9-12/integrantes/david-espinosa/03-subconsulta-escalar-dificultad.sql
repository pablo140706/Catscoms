-- David Espinosa · 03 · Subconsulta escalar sobre dificultad
-- Pregunta: ¿Que profesores que dieron clase en 26/2 superan el promedio general de dificultad en MisProfesores?
SELECT DISTINCT
       p.nombre,
       p.mp_dificultad,
       p.mp_calidad
  FROM profesor p
  JOIN oferta o ON o.profesor = p.id
 WHERE o.periodo = '26/2'
   AND p.mp_dificultad > (
       SELECT AVG(mp_dificultad)
         FROM profesor
 )
 ORDER BY p.mp_dificultad DESC, p.nombre;
