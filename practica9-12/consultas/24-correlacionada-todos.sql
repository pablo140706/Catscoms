-- 24 · Subconsultas correlacionadas (pregunta con «todos» via doble NOT EXISTS)
-- Pregunta: ¿Que periodos tienen oferta academica registrada para TODAS las carreras del catalogo?
SELECT pe.codigo AS periodo,
       pe.inicio,
       pe.fin
  FROM periodo pe
 WHERE NOT EXISTS (
       SELECT 1
         FROM carrera c
        WHERE NOT EXISTS (
              SELECT 1
                FROM oferta o
                JOIN materia m ON m.clave = o.materia
               WHERE o.periodo = pe.codigo
                 AND m.carrera = c.codigo
        )
 )
 ORDER BY pe.codigo;
