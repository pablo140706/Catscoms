-- =====================================================================
--  Portabilidad del esquema Gestorix a MariaDB 11 (Ej. 2.3)
-- =====================================================================
DROP DATABASE IF EXISTS gestorix_port;
CREATE DATABASE gestorix_port CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gestorix_port;

-- 1. carrera
CREATE TABLE carrera (
    codigo          VARCHAR(3)   PRIMARY KEY,
    letra           CHAR(1)      NOT NULL UNIQUE,
    nombre          VARCHAR(100) NOT NULL,
    carga_min_ua    SMALLINT     NOT NULL,
    carga_media_ua  SMALLINT     NOT NULL,
    carga_max_ua    SMALLINT     NOT NULL,
    CHECK (0 < carga_min_ua AND carga_min_ua <= carga_media_ua AND carga_media_ua <= carga_max_ua)
);

-- 2. periodo (CHECK con REGEXP en lugar de ~)
CREATE TABLE periodo (
    codigo  VARCHAR(4) PRIMARY KEY,
    inicio  DATE,
    fin     DATE,
    CHECK (codigo REGEXP '^[0-9]{2}/[12]$'),
    CHECK (fin IS NULL OR inicio IS NULL OR fin >= inicio)
);

-- 3. materia
CREATE TABLE materia (
    clave     VARCHAR(5)   PRIMARY KEY,
    carrera   VARCHAR(3)   NOT NULL,
    nombre    VARCHAR(120) NOT NULL,
    tipo      CHAR(3)      NOT NULL,
    semestre  SMALLINT     NOT NULL,
    creditos  DECIMAL(4,1) NOT NULL,
    ua        SMALLINT     NOT NULL,
    CHECK (tipo IN ('OBL', 'OPT')),
    CHECK (semestre BETWEEN 1 AND 8),
    CHECK (creditos > 0),
    CHECK (ua IN (1, 2)),
    FOREIGN KEY (carrera) REFERENCES carrera(codigo)
);

-- 4. seriacion
CREATE TABLE seriacion (
    materia    VARCHAR(5) NOT NULL,
    requisito  VARCHAR(5) NOT NULL,
    PRIMARY KEY (materia, requisito),
    CHECK (materia <> requisito),
    FOREIGN KEY (materia) REFERENCES materia(clave),
    FOREIGN KEY (requisito) REFERENCES materia(clave)
);

-- 5. profesor (VARCHAR en lugar de TEXT para indice UNIQUE en MariaDB)
CREATE TABLE profesor (
    id              INT           AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(120)  NOT NULL UNIQUE,
    mp_calidad      DECIMAL(3,1)  CHECK (mp_calidad BETWEEN 0 AND 10),
    mp_recomiendan  DECIMAL(4,1)  CHECK (mp_recomiendan BETWEEN 0 AND 100),
    mp_dificultad   DECIMAL(3,1)  CHECK (mp_dificultad BETWEEN 0 AND 10)
);

-- 6. bloque
CREATE TABLE bloque (
    numero  SMALLINT PRIMARY KEY CHECK (numero BETWEEN 1 AND 9),
    inicio  TIME     NOT NULL UNIQUE,
    fin     TIME     NOT NULL UNIQUE,
    CHECK (fin > inicio)
);

-- 7. oferta (columna generada STORED equivalente y CHECK con REGEXP)
CREATE TABLE oferta (
    id        INT         AUTO_INCREMENT PRIMARY KEY,
    periodo   VARCHAR(4)  NOT NULL,
    grupo     VARCHAR(5)  NOT NULL,
    materia   VARCHAR(5)  NOT NULL,
    profesor  INT         NOT NULL,
    turno     CHAR(1)     GENERATED ALWAYS AS (SUBSTRING(grupo, 3, 1)) STORED,
    edificio  VARCHAR(10),
    salon     VARCHAR(10),
    CHECK (grupo REGEXP '^[1-8][ABC][MVX][1-9][0-9]?$'),
    UNIQUE (periodo, grupo, materia, profesor),
    FOREIGN KEY (periodo) REFERENCES periodo(codigo),
    FOREIGN KEY (materia) REFERENCES materia(clave),
    FOREIGN KEY (profesor) REFERENCES profesor(id)
);

-- 8. sesion
CREATE TABLE sesion (
    oferta  INT      NOT NULL,
    dia     SMALLINT NOT NULL CHECK (dia BETWEEN 1 AND 6),
    bloque  SMALLINT NOT NULL,
    PRIMARY KEY (oferta, dia, bloque),
    FOREIGN KEY (oferta) REFERENCES oferta(id) ON DELETE CASCADE,
    FOREIGN KEY (bloque) REFERENCES bloque(numero)
);

-- 9. cupo
CREATE TABLE cupo (
    periodo    VARCHAR(4) NOT NULL,
    grupo      VARCHAR(5) NOT NULL,
    materia    VARCHAR(5) NOT NULL,
    cupo       SMALLINT   NOT NULL CHECK (cupo >= 0),
    inscritos  SMALLINT   NOT NULL CHECK (inscritos >= 0),
    PRIMARY KEY (periodo, grupo, materia),
    CHECK (grupo REGEXP '^[1-8][ABC][MVX][1-9][0-9]?$'),
    FOREIGN KEY (periodo) REFERENCES periodo(codigo),
    FOREIGN KEY (materia) REFERENCES materia(clave)
);

-- Datos reales de la muestra Gestorix (mismos valores de grupo.txt / SAES)
INSERT INTO carrera VALUES
('IA', 'B', 'Ingeniería en Inteligencia Artificial', 4, 6, 9),
('ISC', 'C', 'Ingeniería en Sistemas Computacionales', 4, 7, 9);

INSERT INTO periodo VALUES
('26/2', NULL, NULL),
('27/1', '2026-08-24', '2026-12-18');

INSERT INTO materia VALUES
('B801', 'IA', 'Trabajo terminal II', 'OBL', 8, 12.0, 2),
('C101', 'ISC', 'Fundamentos de programación', 'OBL', 1, 7.5, 1),
('C102', 'ISC', 'Matemáticas discretas', 'OBL', 1, 10.5, 1),
('C103', 'ISC', 'Cálculo', 'OBL', 1, 7.5, 1),
('C104', 'ISC', 'Análisis vectorial', 'OBL', 1, 7.5, 1),
('C105', 'ISC', 'Comunicación oral y escrita', 'OBL', 1, 7.5, 1),
('C201', 'ISC', 'Algoritmos y estructura de datos', 'OBL', 2, 7.5, 1),
('C202', 'ISC', 'Álgebra lineal', 'OBL', 2, 9.0, 1),
('C203', 'ISC', 'Cálculo aplicado', 'OBL', 2, 7.5, 1),
('C204', 'ISC', 'Mecánica y electromagnetismo', 'OBL', 2, 10.5, 1),
('C205', 'ISC', 'Ingeniería, ética y sociedad', 'OBL', 2, 9.0, 1),
('C206', 'ISC', 'Fundamentos económicos', 'OBL', 2, 7.5, 1);

INSERT INTO seriacion VALUES ('C201','C101'), ('C202','C104'), ('C203','C103');

INSERT INTO profesor (id, nombre, mp_calidad, mp_recomiendan, mp_dificultad) VALUES
(1, 'ALMAZAN FARFAN ROCIO', 7.1, 66.0, 4.2),
(2, 'ARREDONDO SANCHEZ ANA LAURA', NULL, NULL, NULL),
(3, 'BAUTISTA ROSALES SANDRA IVETTE', 4.9, 35.0, 3.8),
(4, 'CASTILLO MARRUFO JUAN ANTONIO', 8.2, 86.0, 3.9),
(5, 'DORANTES VILLA CLAUDIA JISELA', 6.7, 57.0, 3.1),
(6, 'DURÀN CAMARILLO EDMUNDO RENÈ', 6.4, 61.0, 3.8),
(7, 'FIGUEROA DEL PRADO FELIPE DE JESUS', 7.0, 63.0, 3.6),
(8, 'FLORES FUENTES NARIA ADRIANA', 9.2, 94.0, 4.2),
(9, 'GUZMAN AGUILAR FLORENCIO', 7.9, 85.0, 1.6),
(10, 'HERRERA YAÑEZ CRISPIN', 5.9, 45.0, 4.1),
(11, 'LEAL PACHECO CHRISTIAN RENE', 8.7, 100.0, 2.7),
(12, 'RESENDIZ MUÑOZ ROCIO', 5.8, 43.0, 5.1),
(13, 'REYES BERMEJO TLATOANI DE JESUS', 6.4, 48.0, 5.2),
(14, 'RODRIGUEZ VILLARREAL JOSE GREGORIO', 7.8, 75.0, 4.0),
(15, 'SALINAS HERNANDEZ ENCARNACION', 6.6, 54.0, 5.7),
(16, 'SANCHEZ MORENO ADRIANA DE LA P', 9.4, 94.0, 0.9),
(17, 'TECLA PARRA ROBERTO', 7.2, 79.0, 1.5),
(18, 'VAZQUEZ GONZALEZ LEONOR', 8.0, 91.0, 3.3),
(19, 'VIVEROS VELA KARINA', 8.3, 86.0, 3.6);

INSERT INTO bloque VALUES
(1, '07:00:00', '08:30:00'),
(2, '08:30:00', '10:00:00'),
(3, '10:30:00', '12:00:00'),
(4, '12:00:00', '13:30:00'),
(5, '13:30:00', '15:00:00');

INSERT INTO oferta (id, periodo, grupo, materia, profesor, edificio, salon) VALUES
(1,'26/2','1CM1','C101',12,'1','206'),
(2,'26/2','1CM1','C102',10,'1','206'),
(3,'26/2','1CM1','C103',5,'1','206'),
(4,'26/2','1CM1','C104',9,'1','206'),
(5,'26/2','1CM1','C105',16,'1','206'),
(6,'26/2','1CM8','C102',13,'2','111'),
(7,'26/2','1CM8','C103',11,'1','012'),
(8,'26/2','2CM1','C201',17,'1','007'),
(9,'26/2','2CM1','C202',9,'1','007'),
(10,'26/2','2CM1','C203',19,'3','111'),
(11,'26/2','2CM1','C204',15,'1','007'),
(12,'26/2','2CM1','C205',2,'1','007'),
(13,'26/2','2CM1','C206',4,'1','007'),
(14,'27/1','1CM1','C101',12,'1','206'),
(15,'27/1','1CM1','C102',18,'1','206'),
(16,'27/1','1CM1','C103',8,'1','206'),
(17,'27/1','1CM1','C104',14,'1','206'),
(18,'27/1','1CM1','C105',16,'1','206'),
(19,'27/1','1CM8','C103',8,NULL,NULL),
(20,'27/1','2CM1','C201',17,'1','007'),
(21,'27/1','2CM1','C202',9,'1','007'),
(22,'27/1','2CM1','C203',19,'1','007'),
(23,'27/1','2CM1','C204',15,'1','007'),
(24,'27/1','2CM1','C205',2,'1','007'),
(25,'27/1','2CM1','C206',4,'1','007'),
(26,'27/1','8BM1','B801',6,NULL,NULL),
(27,'27/1','8BM1','B801',7,NULL,NULL),
(28,'27/1','8BM1','B801',12,NULL,NULL),
(29,'27/1','8BM2','B801',1,NULL,NULL),
(30,'27/1','8BM2','B801',3,NULL,NULL);

INSERT INTO cupo VALUES
('26/2','1CM1','C101',36,34),('26/2','1CM1','C102',36,38),('26/2','1CM1','C103',36,35),
('26/2','1CM1','C104',36,38),('26/2','1CM1','C105',36,34),('26/2','1CM8','C102',36,8),
('26/2','1CM8','C103',36,36),('26/2','2CM1','C201',36,37),('26/2','2CM1','C202',36,37),
('26/2','2CM1','C203',36,36),('26/2','2CM1','C204',36,28),('26/2','2CM1','C205',36,36),
('26/2','2CM1','C206',36,36),('27/1','1CM1','C101',36,36),('27/1','1CM1','C102',36,36),
('27/1','1CM1','C103',38,38),('27/1','1CM1','C104',35,35),('27/1','1CM1','C105',38,38),
('27/1','1CM8','C103',37,37),('27/1','2CM1','C201',36,36),('27/1','2CM1','C202',36,39),
('27/1','2CM1','C203',36,36),('27/1','2CM1','C204',36,33),('27/1','2CM1','C205',36,37),
('27/1','2CM1','C206',36,37),('27/1','8BM1','B801',36,29),('27/1','8BM2','B801',36,13);

-- =====================================================================
--  5 consultas de portabilidad (comparacion PostgreSQL vs MariaDB)
-- =====================================================================

-- C1: Profesores sin metrica MisProfesores (manejo de NULL)
SELECT id, nombre
  FROM profesor
 WHERE mp_calidad IS NULL
 ORDER BY nombre;

-- C2: Sobrecupo en 27/1 usando CONCAT (cuidado con || en MariaDB!)
SELECT c.grupo,
       CONCAT(m.clave, ' - ', m.nombre) AS asignatura,
       c.cupo,
       c.inscritos,
       (c.inscritos - c.cupo) AS exceso
  FROM cupo c
  JOIN materia m ON m.clave = c.materia
 WHERE c.periodo = '27/1'
   AND c.inscritos > c.cupo
 ORDER BY exceso DESC, c.grupo, m.clave;

-- C3: Demostracion del peligro de || en MariaDB (sin PIPES_AS_CONCAT devuelve 0!)
SELECT CONCAT('C101', ' - ', 'ISC') AS con_concat,
       ('C101' || ' - ' || 'ISC') AS con_doble_pipe;

-- C4: Agregacion con HAVING sobre oferta 27/1
SELECT o.grupo,
       COUNT(DISTINCT o.materia) AS materias,
       COUNT(*) AS ofertas_totales
  FROM oferta o
 WHERE o.periodo = '27/1'
 GROUP BY o.grupo
HAVING COUNT(*) >= 2
 ORDER BY o.grupo;

-- C5: Division (grupos en 27/1 que ofrecen todas las materias de 1er semestre)
SELECT DISTINCT o.grupo
  FROM oferta o
 WHERE o.periodo = '27/1'
   AND NOT EXISTS (
       SELECT 1
         FROM materia m
        WHERE m.semestre = 1
          AND NOT EXISTS (
              SELECT 1
                FROM oferta x
               WHERE x.periodo = '27/1'
                 AND x.grupo = o.grupo
                 AND x.materia = m.clave
          )
   )
 ORDER BY o.grupo;
