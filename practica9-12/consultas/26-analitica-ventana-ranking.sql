-- 26 · Consultas analiticas (funcion de ventana DENSE_RANK)
-- Pregunta: En 27/1, ¿como se clasifican los profesores por calidad de MisProfesores dentro de cada grupo?
SELECT o.grupo,
       m.clave,
       p.nombre,
       p.mp_calidad,
       DENSE_RANK() OVER (
           PARTITION BY o.grupo
           ORDER BY p.mp_calidad DESC NULLS LAST
       ) AS ranking_en_grupo
  FROM oferta o
  JOIN materia m  ON m.clave = o.materia
  JOIN profesor p ON p.id = o.profesor
 WHERE o.periodo = '27/1'
 ORDER BY o.grupo, ranking_en_grupo, p.nombre;
