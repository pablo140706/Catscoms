-- Emiliano Estrada Sánchez · 01 · Agrupacion con HAVING sobre sesiones
-- Pregunta: En 26/2, ¿que edificios concentran mas de 10 sesiones semanales registradas?
SELECT COALESCE(o.edificio, 'Sin edificio') AS edificio,
       COUNT(*) AS total_sesiones
  FROM oferta o
  JOIN sesion s ON s.oferta = o.id
 WHERE o.periodo = '26/2'
 GROUP BY COALESCE(o.edificio, 'Sin edificio')
HAVING COUNT(*) > 10
 ORDER BY total_sesiones DESC, edificio;
