-- 10 · Agrupacion (GROUP BY con HAVING sobre profesores)
-- Pregunta: ¿Que profesores tienen al menos 2 ofertas entre 26/2 y 27/1 y en cuantos periodos distintos aparecen?
SELECT p.id,
       p.nombre,
       COUNT(*)                  AS total_ofertas,
       COUNT(DISTINCT o.periodo) AS periodos_distintos
  FROM profesor p
  JOIN oferta o ON o.profesor = p.id
 GROUP BY p.id, p.nombre
HAVING COUNT(*) >= 2
 ORDER BY total_ofertas DESC, p.nombre;
