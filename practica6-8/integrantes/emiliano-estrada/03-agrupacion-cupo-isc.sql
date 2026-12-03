-- Emiliano · 03 · Reunión theta + agrupación con suma
-- Pregunta: en 27/1, ¿cuál es el cupo total y el total de inscritos acumulados por cada grupo de ISC?
-- Álgebra:
--   γ cupo.grupo; sum(cupo.cupo)→cupo_total, sum(cupo.inscritos)→inscritos_total (
--     σ periodo = '27/1' (cupo) ⨝ cupo.materia = materia.clave σ carrera = 'ISC' (materia)
--   )
SELECT c.grupo,
       sum(c.cupo) AS cupo_total,
       sum(c.inscritos) AS inscritos_total
FROM cupo c
JOIN materia m ON c.materia = m.clave
WHERE c.periodo = '27/1' AND m.carrera = 'ISC'
GROUP BY c.grupo
ORDER BY c.grupo;