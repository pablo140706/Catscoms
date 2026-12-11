-- 01 · Proyeccion, duplicados y orden (DISTINCT)
-- Pregunta: ¿Que combinaciones distintas de edificio y salon se utilizan en el periodo 27/1?
SELECT DISTINCT
       COALESCE(o.edificio, 'Sin edificio') AS edificio,
       COALESCE(o.salon, 'Sin salon')       AS salon
  FROM oferta o
 WHERE o.periodo = '27/1'
 ORDER BY edificio, salon;
SELECT * FROM tabla_inexistente_para_prueba_ci;
