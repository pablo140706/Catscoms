-- 03 · Condiciones (LIKE)
-- Pregunta: ¿Que materias contienen "Cálculo" o "programación" en su nombre y a que semestre pertenecen?
SELECT clave,
       nombre,
       semestre,
       creditos
  FROM materia
 WHERE nombre LIKE '%Cálculo%'
    OR nombre LIKE '%programación%'
 ORDER BY semestre, clave;
