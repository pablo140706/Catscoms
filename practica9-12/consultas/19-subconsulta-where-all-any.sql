-- 19 · Subconsultas en WHERE (ALL y ANY con varias filas)
-- Pregunta: ¿Que registros de cupo en 27/1 tienen mas inscritos que TODOS los grupos de Trabajo Terminal II (B801)?
SELECT periodo,
       grupo,
       materia,
       cupo,
       inscritos
  FROM cupo
 WHERE periodo = '27/1'
   AND inscritos > ALL (
       SELECT inscritos
         FROM cupo
        WHERE materia = 'B801'
   )
 ORDER BY inscritos DESC, grupo, materia;
