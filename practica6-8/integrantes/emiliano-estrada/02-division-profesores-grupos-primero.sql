-- Emiliano · 02 · División
-- Pregunta: ¿qué profesores dan clase en 27/1 en TODOS los grupos que ofrecen materias de 1.er semestre?
-- Álgebra:
--   π profesor.nombre (
--     ρ id←profesor (
--       π profesor, grupo (σ periodo = '27/1' (oferta))
--       ÷
--       π grupo (σ periodo = '27/1' (oferta) ⨝ oferta.materia = materia.clave σ semestre = 1 (materia))
--     ) ⨝ profesor
--   )
SELECT p.nombre
FROM profesor p
WHERE NOT EXISTS (
    SELECT DISTINCT o1.grupo
    FROM oferta o1
    JOIN materia m ON o1.materia = m.clave
    WHERE o1.periodo = '27/1' AND m.semestre = 1
      AND NOT EXISTS (
          SELECT 1
          FROM oferta o2
          WHERE o2.periodo = '27/1'
            AND o2.profesor = p.id
            AND o2.grupo = o1.grupo
      )
)
ORDER BY p.nombre;