-- Pablo Mora · 01 · Conjuntos (EXCEPT)
-- Pregunta: ¿Que profesores impartieron en 27/1 que NO habian impartido en 26/2?
SELECT p.id, p.nombre
  FROM profesor p
 WHERE p.id IN (
       SELECT profesor FROM oferta WHERE periodo = '27/1'
       EXCEPT
       SELECT profesor FROM oferta WHERE periodo = '26/2'
 )
 ORDER BY p.nombre;
