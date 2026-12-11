-- 27 · Consultas analiticas (funciones de ventana SUM y AVG OVER)
-- Pregunta: En 27/1, ¿cual es el acumulado de inscritos por grupo y el porcentaje que aporta cada materia al total de su grupo?
SELECT c.grupo,
       c.materia,
       c.cupo,
       c.inscritos,
       SUM(c.inscritos) OVER (PARTITION BY c.grupo) AS total_inscritos_grupo,
       SUM(c.inscritos) OVER (
           PARTITION BY c.grupo
           ORDER BY c.materia
       ) AS acumulado_inscritos,
       ROUND(
           100.0 * c.inscritos / NULLIF(SUM(c.inscritos) OVER (PARTITION BY c.grupo), 0),
           2
       ) AS pct_del_grupo
  FROM cupo c
 WHERE c.periodo = '27/1'
 ORDER BY c.grupo, c.materia;
