-- 04 · Condiciones (BETWEEN e IN)
-- Pregunta: ¿Que ofertas en 27/1 corresponden a materias con 7.5 a 10.5 creditos cuya clave este en C102, C202 o C204?
SELECT o.grupo,
       m.clave,
       m.nombre,
       m.creditos,
       p.nombre AS profesor
  FROM oferta o
  JOIN materia m  ON m.clave = o.materia
  JOIN profesor p ON p.id = o.profesor
 WHERE o.periodo = '27/1'
   AND m.creditos BETWEEN 7.5 AND 10.5
   AND m.clave IN ('C102', 'C202', 'C204')
 ORDER BY o.grupo, m.clave;
