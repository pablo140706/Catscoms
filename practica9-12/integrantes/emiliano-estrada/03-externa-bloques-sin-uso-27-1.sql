-- Emiliano Estrada Sánchez · 03 · Reunion externa (LEFT JOIN sobre bloques)
-- Pregunta: ¿Cuantas sesiones hay en cada bloque horario del catalogo durante 27/1, incluyendo bloques sin uso?
SELECT b.numero,
       b.inicio,
       b.fin,
       COUNT(s.oferta) AS sesiones_en_27_1
  FROM bloque b
  LEFT JOIN (
       SELECT se.oferta, se.bloque
         FROM sesion se
         JOIN oferta o ON o.id = se.oferta
        WHERE o.periodo = '27/1'
  ) s ON s.bloque = b.numero
 GROUP BY b.numero, b.inicio, b.fin
 ORDER BY b.numero;
