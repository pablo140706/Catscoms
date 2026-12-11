-- 20 · Subconsultas en FROM (tabla derivada: maximo de inscritos por periodo)
-- Pregunta: En cada periodo, ¿cual es el grupo con mayor suma total de inscritos acumulados?
SELECT t.periodo,
       t.grupo,
       t.total_inscritos
  FROM (
       SELECT periodo,
              grupo,
              SUM(inscritos) AS total_inscritos
         FROM cupo
        GROUP BY periodo, grupo
  ) t
  JOIN (
       SELECT periodo,
              MAX(total_inscritos) AS max_inscritos
         FROM (
              SELECT periodo,
                     grupo,
                     SUM(inscritos) AS total_inscritos
                FROM cupo
               GROUP BY periodo, grupo
         ) s
        GROUP BY periodo
  ) m
    ON m.periodo = t.periodo
   AND m.max_inscritos = t.total_inscritos
 ORDER BY t.periodo, t.grupo;
