-- 12 · Reunion (LEFT JOIN vs INNER JOIN)
-- Pregunta: ¿Todas las materias de ISC y su requisito previo (si lo tienen), mostrando las que una reunion interna perderia?
SELECT m.clave,
       m.nombre   AS materia,
       m.semestre,
       s.requisito,
       r.nombre   AS nombre_requisito
  FROM materia m
  LEFT JOIN seriacion s ON s.materia = m.clave
  LEFT JOIN materia r   ON r.clave = s.requisito
 WHERE m.carrera = 'ISC'
 ORDER BY m.semestre, m.clave;
