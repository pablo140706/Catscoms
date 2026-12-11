-- 11 · Reunion (INNER JOIN)
-- Pregunta: ¿Que materias tienen un requisito de seriacion y cual es el nombre de ambas materias?
SELECT m.clave    AS clave_materia,
       m.nombre   AS materia,
       r.clave    AS clave_requisito,
       r.nombre   AS requisito
  FROM seriacion s
 INNER JOIN materia m ON m.clave = s.materia
 INNER JOIN materia r ON r.clave = s.requisito
 ORDER BY m.clave, r.clave;
