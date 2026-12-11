-- David Espinosa · 01 · Reunion y agregacion por semestre
-- Pregunta: En 27/1, ¿cuanto cupo, inscritos y lugares disponibles netos hay por cada semestre?
SELECT m.semestre,
       SUM(c.cupo)             AS cupo_total,
       SUM(c.inscritos)        AS inscritos_total,
       SUM(c.cupo - c.inscritos) AS disponibles_netos
  FROM cupo c
  JOIN materia m ON m.clave = c.materia
 WHERE c.periodo = '27/1'
 GROUP BY m.semestre
 ORDER BY m.semestre;
