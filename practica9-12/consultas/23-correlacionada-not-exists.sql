-- 23 · Subconsultas correlacionadas (NOT EXISTS)
-- Pregunta: ¿Que profesores del catalogo NO tienen ninguna oferta asignada en el periodo 27/1?
SELECT p.id,
       p.nombre,
       p.mp_calidad
  FROM profesor p
 WHERE NOT EXISTS (
       SELECT 1
         FROM oferta o
        WHERE o.profesor = p.id
          AND o.periodo = '27/1'
 )
 ORDER BY p.nombre;
