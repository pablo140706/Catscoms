-- 02 · Proyeccion, duplicados y orden (ORDER BY multicolumna)
-- Pregunta: ¿Que profesores tienen evaluacion en MisProfesores, ordenados por calidad descendente, dificultad ascendente y nombre?
SELECT nombre,
       mp_calidad,
       mp_dificultad,
       mp_recomiendan
  FROM profesor
 WHERE mp_calidad IS NOT NULL
 ORDER BY mp_calidad DESC, mp_dificultad ASC, nombre ASC;
