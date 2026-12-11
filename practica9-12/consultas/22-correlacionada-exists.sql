-- 22 · Subconsultas correlacionadas (EXISTS)
-- Pregunta: ¿Que materias del periodo 27/1 tienen al menos una sesion programada los lunes (dia 1) a primera hora (bloque 1)?
SELECT m.clave,
       m.nombre,
       m.semestre
  FROM materia m
 WHERE EXISTS (
       SELECT 1
         FROM oferta o
         JOIN sesion s ON s.oferta = o.id
        WHERE o.periodo = '27/1'
          AND o.materia = m.clave
          AND s.dia = 1
          AND s.bloque = 1
 )
 ORDER BY m.clave;
