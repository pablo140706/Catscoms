-- Emiliano · 01 · Reunión externa izquierda + agrupación
-- Pregunta: ¿cuántas materias tienen como requisito a cada materia de 1.er semestre, contando las que no son requisito de ninguna?
-- Álgebra:
--   γ materia.clave, materia.nombre; count(seriacion.materia)→materias_que_la_piden (
--     σ semestre = 1 (materia) ⟕ materia.clave = seriacion.requisito seriacion
--   )
SELECT m.clave, m.nombre, count(s.materia) AS materias_que_la_piden
FROM materia m
LEFT JOIN seriacion s ON m.clave = s.requisito
WHERE m.semestre = 1
GROUP BY m.clave, m.nombre
ORDER BY m.clave;