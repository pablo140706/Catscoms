-- 15 · Operaciones de conjuntos (UNION)
-- Pregunta: ¿Que profesores imparten clase en 27/1 o tienen calidad >= 9.0 en MisProfesores (sin duplicados)?
SELECT p.id, p.nombre
  FROM profesor p
  JOIN oferta o ON o.profesor = p.id
 WHERE o.periodo = '27/1'
UNION
SELECT p.id, p.nombre
  FROM profesor p
 WHERE p.mp_calidad >= 9.0
 ORDER BY nombre;
