-- 18 · Subconsultas en WHERE (IN con varias filas)
-- Pregunta: ¿Que materias funcionan como requisito previo de alguna otra materia segun seriacion?
SELECT clave,
       nombre,
       semestre
  FROM materia
 WHERE clave IN (
       SELECT requisito
         FROM seriacion
 )
 ORDER BY clave;
