-- Pablo Mora · 03 · Ranking de menor dificultad en 1er semestre (27/1)
-- Pregunta: En 27/1, ¿como se ordenan por menor dificultad en MisProfesores los profesores de 1er semestre?
SELECT p.nombre,
       p.mp_dificultad,
       p.mp_calidad,
       RANK() OVER (ORDER BY p.mp_dificultad ASC, p.mp_calidad DESC) AS pos_facilidad
  FROM oferta o
  JOIN materia m  ON m.clave = o.materia
  JOIN profesor p ON p.id = o.profesor
 WHERE o.periodo = '27/1'
   AND m.semestre = 1
 GROUP BY p.id, p.nombre, p.mp_dificultad, p.mp_calidad
 ORDER BY pos_facilidad, p.nombre;
