-- 07 · Funciones agregadas (SUM, AVG, MIN, MAX)
-- Pregunta: ¿Cual es el cupo total, el total de inscritos, el promedio, minimo y maximo de cupo por registro en el periodo 27/1?
SELECT COUNT(*)                   AS total_registros_cupo,
       SUM(cupo)                  AS suma_cupo,
       SUM(inscritos)             AS suma_inscritos,
       SUM(cupo - inscritos)      AS balance_disponibles,
       ROUND(AVG(inscritos), 2)   AS promedio_inscritos,
       MIN(inscritos)             AS min_inscritos,
       MAX(inscritos)             AS max_inscritos
  FROM cupo
 WHERE periodo = '27/1';
