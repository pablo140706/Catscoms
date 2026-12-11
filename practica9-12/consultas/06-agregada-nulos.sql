-- 06 · Funciones agregadas (efecto de NULL)
-- Pregunta: ¿Cuantos profesores hay en total frente a cuantos tienen calidad en MisProfesores, y cual es su promedio real vs tratando NULL como 0?
SELECT COUNT(*)                                     AS total_profesores,
       COUNT(mp_calidad)                            AS con_calidad_mp,
       COUNT(*) - COUNT(mp_calidad)                 AS sin_calidad_mp,
       ROUND(AVG(mp_calidad), 2)                    AS promedio_ignora_null,
       ROUND(AVG(COALESCE(mp_calidad, 0)), 2)       AS promedio_con_cero,
       MIN(mp_calidad)                              AS min_calidad,
       MAX(mp_calidad)                              AS max_calidad
  FROM profesor;
