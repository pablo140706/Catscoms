-- 17 · Subconsultas en WHERE (escalar de una sola fila)
-- Pregunta: ¿Que profesores superan el promedio general de calidad en MisProfesores?
SELECT nombre,
       mp_calidad,
       mp_dificultad
  FROM profesor
 WHERE mp_calidad > (
       SELECT AVG(mp_calidad)
         FROM profesor
 )
 ORDER BY mp_calidad DESC, nombre;
