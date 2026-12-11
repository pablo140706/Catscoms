-- 05 · Condiciones (manejo correcto de NULL)
-- Pregunta: ¿Que ofertas del periodo 27/1 no tienen salon asignado (IS NULL) y como se muestra con COALESCE?
SELECT o.id AS oferta_id,
       o.grupo,
       o.materia,
       p.nombre AS profesor,
       o.edificio,
       COALESCE(o.salon, 'SIN ASIGNAR') AS salon_mostrado
  FROM oferta o
  JOIN profesor p ON p.id = o.profesor
 WHERE o.periodo = '27/1'
   AND o.salon IS NULL
 ORDER BY o.grupo, o.materia, p.nombre;
