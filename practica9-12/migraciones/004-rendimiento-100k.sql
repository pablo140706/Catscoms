-- =====================================================================
--  Migracion 004 · Tabla de 120,000 filas e indice (Ej. 3.3)
-- =====================================================================
BEGIN;

CREATE TABLE registro_solicitud_100k (
    id               BIGSERIAL    PRIMARY KEY,
    periodo          VARCHAR(4)   NOT NULL,
    materia          VARCHAR(5)   NOT NULL,
    grupo            VARCHAR(5)   NOT NULL,
    boleta           CHAR(10)     NOT NULL,
    estado           VARCHAR(12)  NOT NULL,
    fecha_solicitud  TIMESTAMPTZ  NOT NULL
);

INSERT INTO registro_solicitud_100k (periodo, materia, grupo, boleta, estado, fecha_solicitud)
SELECT
    CASE WHEN g % 5 = 0 THEN '26/2' ELSE '27/1' END AS periodo,
    (ARRAY['C101','C102','C103','C104','C105','C201','C202','C203','C204','C205','C206','B801'])[1 + (g % 12)] AS materia,
    (ARRAY['1CM1','1CM8','2CM1','8BM1','8BM2'])[1 + (g % 7) % 5] AS grupo,
    lpad((2024630000 + (g % 9500))::text, 10, '0') AS boleta,
    CASE
        WHEN g % 19 = 0 THEN 'RECHAZADA'
        WHEN g % 5  = 0 THEN 'PENDIENTE'
        ELSE 'ACEPTADA'
    END AS estado,
    TIMESTAMPTZ '2026-08-01 07:00:00-06' + (g * INTERVAL '15 seconds') AS fecha_solicitud
FROM generate_series(1, 120000) AS g;

CREATE INDEX idx_reg_sol_filtro
    ON registro_solicitud_100k (periodo, materia, estado);

ANALYZE registro_solicitud_100k;

GRANT SELECT ON registro_solicitud_100k TO gestorix_consulta, gestorix_app;

COMMIT;
