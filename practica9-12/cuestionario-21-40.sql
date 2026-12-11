-- =====================================================================
--  Ejercicio 3.2 · Preguntas 21 a 40 de universidad_avanzada (2027-1)
-- =====================================================================

-- 21. Lista el nombre completo de todos los profesores con su departamento
SELECT p.DNI,
       p.nombre || ' ' || p.apellido AS nombre_completo,
       d.nombre AS departamento
  FROM profesores p
  LEFT JOIN departamentos d ON d.id_departamento = p.id_departamento
 ORDER BY p.DNI;

-- 22. ¿Cuantos estudiantes estan inscritos en asignaturas del departamento 'Ciencias de la Computacion'?
SELECT COUNT(DISTINCT i.matricula_estudiante) AS estudiantes_en_cs
  FROM inscripciones i
  JOIN grupos g        ON g.id_grupo = i.id_grupo
  JOIN asignaturas a   ON a.codigo = g.codigo_asignatura
  JOIN departamentos d ON d.id_departamento = a.id_departamento
 WHERE d.nombre = 'Ciencias de la Computación';

-- 23. Muestra todas las asignaturas con sus prerequisitos (nombre de ambas)
SELECT a.codigo  AS codigo_asignatura,
       a.nombre  AS asignatura,
       p.codigo  AS codigo_prerequisito,
       p.nombre  AS prerequisito,
       pr.obligatorio
  FROM prerequisitos pr
  JOIN asignaturas a ON a.codigo = pr.asignatura
  JOIN asignaturas p ON p.codigo = pr.prerequisito
 ORDER BY a.codigo, p.codigo;

-- 24. ¿Cuantos profesores de categoria 'TIT' imparten grupos en semestre 2024-1?
SELECT COUNT(DISTINCT g.dni_profesor) AS profesores_tit_2024_1
  FROM grupos g
  JOIN profesores p ON p.DNI = g.dni_profesor
 WHERE p.categoria = 'TIT'
   AND g.semestre = '2024-1';

-- 25. ¿Cuantos estudiantes tienen como tutor a un profesor del departamento 'Matematicas'?
SELECT COUNT(*) AS estudiantes_tutor_matematicas
  FROM estudiantes e
  JOIN profesores p    ON p.DNI = e.tutor_dni
  JOIN departamentos d ON d.id_departamento = p.id_departamento
 WHERE d.nombre = 'Matemáticas';

-- 26. ¿Cual es el nombre del profesor con el salario mas alto? (soporta empates)
SELECT DNI,
       nombre || ' ' || apellido AS nombre_completo,
       salario
  FROM profesores
 WHERE salario = (SELECT MAX(salario) FROM profesores)
 ORDER BY DNI;

-- 27. ¿Cuantos profesores ganan mas que el salario promedio?
SELECT COUNT(*) AS profesores_arriba_promedio
  FROM profesores
 WHERE salario > (SELECT AVG(salario) FROM profesores);

-- 28. ¿Cual es el nombre del estudiante con el promedio mas alto? (soporta empates)
SELECT matricula,
       nombre || ' ' || apellido AS nombre_completo,
       promedio
  FROM estudiantes
 WHERE promedio = (SELECT MAX(promedio) FROM estudiantes)
 ORDER BY matricula;

-- 29. ¿Cuantas asignaturas tienen mas creditos totales (teoria+practica) que el promedio?
SELECT COUNT(*) AS asignaturas_arriba_promedio
  FROM asignaturas
 WHERE (creditos_teoria + creditos_practica) > (
       SELECT AVG(creditos_teoria + creditos_practica)
         FROM asignaturas
 );

-- 30. ¿Que departamento tiene el mayor presupuesto? (nombre, soporta empates)
SELECT id_departamento,
       nombre,
       presupuesto
  FROM departamentos
 WHERE presupuesto = (SELECT MAX(presupuesto) FROM departamentos)
 ORDER BY id_departamento;

-- 31. ¿Que departamento tiene mas profesores? (nombre y cantidad, soporta empates)
WITH conteo AS (
    SELECT d.id_departamento,
           d.nombre,
           COUNT(p.DNI) AS total_profesores
      FROM departamentos d
      LEFT JOIN profesores p ON p.id_departamento = d.id_departamento
     GROUP BY d.id_departamento, d.nombre
)
SELECT nombre,
       total_profesores
  FROM conteo
 WHERE total_profesores = (SELECT MAX(total_profesores) FROM conteo)
 ORDER BY nombre;

-- 32. ¿Que profesor imparte mas grupos en semestre 2024-1? (nombre completo, soporta empates)
WITH conteo AS (
    SELECT p.DNI,
           p.nombre || ' ' || p.apellido AS nombre_completo,
           COUNT(g.id_grupo) AS total_grupos
      FROM profesores p
      JOIN grupos g ON g.dni_profesor = p.DNI
     WHERE g.semestre = '2024-1'
     GROUP BY p.DNI, p.nombre, p.apellido
)
SELECT nombre_completo,
       total_grupos
  FROM conteo
 WHERE total_grupos = (SELECT MAX(total_grupos) FROM conteo)
 ORDER BY nombre_completo;

-- 33. ¿Cuantos estudiantes tiene cada tutor? (solo tutores con mas de 2 estudiantes)
SELECT p.DNI,
       p.nombre || ' ' || p.apellido AS tutor,
       COUNT(e.matricula) AS total_tutorados
  FROM profesores p
  JOIN estudiantes e ON e.tutor_dni = p.DNI
 GROUP BY p.DNI, p.nombre, p.apellido
HAVING COUNT(e.matricula) > 2
 ORDER BY total_tutorados DESC, tutor;

-- 34. ¿Cual es el promedio de calificaciones finales de estudiantes aprobados?
SELECT ROUND(AVG(calificacion_final), 2) AS promedio_aprobados
  FROM inscripciones
 WHERE estado = 'Aprobado';

-- 35. ¿Cuantas asignaturas hay por cada nivel? (Basico, Intermedio, Avanzado, Especializacion)
SELECT nivel,
       COUNT(*) AS total_asignaturas
  FROM asignaturas
 GROUP BY nivel
 ORDER BY CASE nivel
              WHEN 'Básico'          THEN 1
              WHEN 'Intermedio'      THEN 2
              WHEN 'Avanzado'        THEN 3
              WHEN 'Especialización' THEN 4
          END;

-- 36. ¿Cuantos grupos estan al limite o sobrecupo (inscritos >= cupo)? (cifra oficial: grupos.inscritos)
SELECT COUNT(*) AS grupos_al_limite_o_sobrecupo
  FROM grupos
 WHERE inscritos >= cupo;

-- 37. ¿Cuantas asignaturas NO tienen prerequisitos?
SELECT COUNT(*) AS asignaturas_sin_prerequisitos
  FROM asignaturas a
 WHERE NOT EXISTS (
       SELECT 1
         FROM prerequisitos pr
        WHERE pr.asignatura = a.codigo
 );

-- 38. ¿Cuantos profesores NO imparten grupos en el semestre 2024-1?
SELECT COUNT(*) AS profesores_sin_grupos_2024_1
  FROM profesores p
 WHERE NOT EXISTS (
       SELECT 1
         FROM grupos g
        WHERE g.dni_profesor = p.DNI
          AND g.semestre = '2024-1'
 );

-- 39. ¿Cuantos estudiantes tienen promedio superior al promedio general?
SELECT COUNT(*) AS estudiantes_arriba_promedio
  FROM estudiantes
 WHERE promedio > (SELECT AVG(promedio) FROM estudiantes);

-- 40. ¿Cual es la asignatura mas popular (mas inscripciones) en semestre 2024-1? (soporta empates)
WITH conteo AS (
    SELECT a.codigo,
           a.nombre,
           COUNT(i.id_inscripcion) AS inscripciones_muestra,
           SUM(DISTINCT g.inscritos) AS inscritos_oficiales_nota
      FROM asignaturas a
      JOIN grupos g        ON g.codigo_asignatura = a.codigo
      JOIN inscripciones i ON i.id_grupo = g.id_grupo
     WHERE g.semestre = '2024-1'
     GROUP BY a.codigo, a.nombre
)
SELECT codigo,
       nombre,
       inscripciones_muestra
  FROM conteo
 WHERE inscripciones_muestra = (SELECT MAX(inscripciones_muestra) FROM conteo)
 ORDER BY codigo;
