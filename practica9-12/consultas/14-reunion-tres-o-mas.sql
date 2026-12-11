-- 14 · Reunion (tres o mas tablas)
-- Pregunta: ¿Cual es el detalle completo (carrera, materia, profesor, cupo y disponibles) del grupo 2CM1 en el periodo 27/1?
SELECT c.codigo                  AS carrera,
       m.clave,
       m.nombre                  AS materia,
       p.nombre                  AS profesor,
       o.edificio,
       o.salon,
       cu.cupo,
       cu.inscritos,
       (cu.cupo - cu.inscritos)  AS disponibles
  FROM oferta o
  JOIN periodo pe ON pe.codigo = o.periodo
  JOIN materia m  ON m.clave = o.materia
  JOIN carrera c  ON c.codigo = m.carrera
  JOIN profesor p ON p.id = o.profesor
  JOIN cupo cu    ON (cu.periodo, cu.grupo, cu.materia) = (o.periodo, o.grupo, o.materia)
 WHERE o.periodo = '27/1'
   AND o.grupo = '2CM1'
 ORDER BY m.clave;
