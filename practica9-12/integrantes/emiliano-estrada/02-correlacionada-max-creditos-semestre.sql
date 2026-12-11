-- Emiliano Estrada Sánchez · 02 · Subconsulta correlacionada (maximo por semestre)
-- Pregunta: ¿Que materias tienen la mayor cantidad de creditos dentro de su propio semestre?
SELECT m.semestre,
       m.clave,
       m.nombre,
       m.creditos
  FROM materia m
 WHERE m.creditos = (
       SELECT MAX(m2.creditos)
         FROM materia m2
        WHERE m2.semestre = m.semestre
 )
 ORDER BY m.semestre, m.clave;
