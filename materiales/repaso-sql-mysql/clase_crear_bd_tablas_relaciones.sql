-- =====================================================================
--  BASE DE DATOS AVANZADA
--  CLASE: CREAR UNA BASE DE DATOS, TABLAS, RELACIONES E INSERTAR DATOS
--  Motor: MySQL 8  ·  Herramienta: MySQL Workbench
--
--  Cómo usarlo:
--    * Ejecutar la sentencia donde está el cursor:  Ctrl + Enter
--    * Ejecutar todo el script:                     Ctrl + Shift + Enter
--  Los números de sección coinciden con las diapositivas.
--  Las líneas marcadas con  -- ERROR  están comentadas a propósito:
--  quíteles el "-- " una por una para ver el error en vivo.
-- =====================================================================


-- =====================================================================
-- PASO 1. CREAR LA BASE DE DATOS
-- =====================================================================

-- Ver las bases de datos que ya existen en el servidor
SHOW DATABASES;

-- Borramos la base si existía (así el script se puede repetir)
DROP DATABASE IF EXISTS universidad;

-- Crear la base de datos
--   utf8mb4            -> admite tildes, ñ y emojis
--   utf8mb4_spanish_ci -> ordena y compara según reglas del español,
--                         sin distinguir mayúsculas/minúsculas (ci)
CREATE DATABASE IF NOT EXISTS universidad
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_spanish_ci;

-- Seleccionar la base con la que vamos a trabajar
USE universidad;

-- Comprobar cuál es la base activa
SELECT DATABASE();


-- =====================================================================
-- PASO 2. PRIMERA TABLA (SIN RELACIONES): carreras
-- =====================================================================
CREATE TABLE carreras (
    id_carrera   INT          AUTO_INCREMENT,           -- número que se genera solo
    codigo       CHAR(4)      NOT NULL,                 -- longitud fija: 'TSDS'
    nombre       VARCHAR(80)  NOT NULL,                 -- longitud variable
    modalidad    ENUM('Presencial','Semipresencial','En línea')
                              NOT NULL DEFAULT 'Presencial',
    duracion     TINYINT      NOT NULL CHECK (duracion BETWEEN 1 AND 10), -- en semestres
    activa       BOOLEAN      NOT NULL DEFAULT TRUE,    -- BOOLEAN = TINYINT(1)
    creada_en    DATETIME     DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_carreras        PRIMARY KEY (id_carrera),
    CONSTRAINT uq_carreras_codigo UNIQUE (codigo)
);

-- Ver la estructura de la tabla
DESCRIBE carreras;

-- Ver la sentencia completa que MySQL guardó
SHOW CREATE TABLE carreras;


-- =====================================================================
-- PASO 3. TABLA docentes (también es tabla "padre", no depende de nadie)
-- =====================================================================
CREATE TABLE docentes (
    id_docente   INT          AUTO_INCREMENT PRIMARY KEY,
    cedula       CHAR(10)     NOT NULL UNIQUE,
    nombres      VARCHAR(60)  NOT NULL,
    apellidos    VARCHAR(60)  NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    titulo       VARCHAR(80),
    sueldo       DECIMAL(8,2) CHECK (sueldo > 0)        -- 8 dígitos, 2 decimales
);


-- =====================================================================
-- PASO 4. RELACIÓN 1 : N  ->  una carrera tiene muchos estudiantes
--         La clave foránea (FK) va en el lado "muchos": estudiantes
-- =====================================================================
CREATE TABLE estudiantes (
    id_estudiante INT          AUTO_INCREMENT PRIMARY KEY,
    cedula        CHAR(10)     NOT NULL UNIQUE,
    nombres       VARCHAR(60)  NOT NULL,
    apellidos     VARCHAR(60)  NOT NULL,
    email         VARCHAR(100) UNIQUE,                   -- opcional, pero no repetido
    fecha_nac     DATE,
    genero        ENUM('F','M','Otro'),
    ciudad        VARCHAR(50)  NOT NULL DEFAULT 'Loja',
    id_carrera    INT,                                   -- mismo tipo que carreras.id_carrera
    CONSTRAINT fk_estudiantes_carreras
        FOREIGN KEY (id_carrera)
        REFERENCES carreras (id_carrera)
        ON DELETE SET NULL     -- si se borra la carrera, el estudiante queda sin carrera
        ON UPDATE CASCADE      -- si cambia el id de la carrera, se actualiza aquí
);


-- =====================================================================
-- PASO 5. OTRA 1 : N  ->  un docente dicta muchos cursos
-- =====================================================================
CREATE TABLE cursos (
    id_curso     INT          AUTO_INCREMENT PRIMARY KEY,
    codigo       VARCHAR(10)  NOT NULL UNIQUE,
    nombre       VARCHAR(80)  NOT NULL,
    creditos     TINYINT      NOT NULL CHECK (creditos BETWEEN 1 AND 6),
    id_docente   INT,
    CONSTRAINT fk_cursos_docentes
        FOREIGN KEY (id_docente)
        REFERENCES docentes (id_docente)
        ON DELETE RESTRICT     -- no deja borrar un docente que tiene cursos
);


-- =====================================================================
-- PASO 6. RELACIÓN N : M  ->  un estudiante toma muchos cursos y
--         un curso tiene muchos estudiantes.
--         Se resuelve con una TABLA INTERMEDIA: matriculas
-- =====================================================================
CREATE TABLE matriculas (
    id_matricula  INT          AUTO_INCREMENT PRIMARY KEY,
    id_estudiante INT          NOT NULL,
    id_curso      INT          NOT NULL,
    periodo       VARCHAR(10)  NOT NULL,                 -- ej. '2026-2'
    fecha         DATE         NOT NULL DEFAULT (CURRENT_DATE),
    nota          DECIMAL(4,2) CHECK (nota BETWEEN 0 AND 10),
    CONSTRAINT fk_matriculas_estudiantes
        FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_estudiante)
        ON DELETE CASCADE,     -- si se borra el estudiante, se borran sus matrículas
    CONSTRAINT fk_matriculas_cursos
        FOREIGN KEY (id_curso)      REFERENCES cursos (id_curso)
        ON DELETE RESTRICT,
    -- un estudiante no se matricula dos veces en el mismo curso y periodo
    CONSTRAINT uq_matricula UNIQUE (id_estudiante, id_curso, periodo)
);


-- =====================================================================
-- PASO 7. RELACIÓN 1 : 1  ->  cada estudiante tiene UNA ficha médica
--         Es una FK que además es UNIQUE
-- =====================================================================
CREATE TABLE fichas_medicas (
    id_ficha       INT AUTO_INCREMENT PRIMARY KEY,
    id_estudiante  INT NOT NULL UNIQUE,                  -- UNIQUE convierte 1:N en 1:1
    tipo_sangre    ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
    alergias       TEXT,
    CONSTRAINT fk_fichas_estudiantes
        FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_estudiante)
        ON DELETE CASCADE
);

-- Revisar lo creado
SHOW TABLES;
DESCRIBE estudiantes;
DESCRIBE matriculas;

-- Ver todas las claves foráneas de la base (diccionario de datos)
SELECT TABLE_NAME, CONSTRAINT_NAME, REFERENCED_TABLE_NAME
FROM   information_schema.KEY_COLUMN_USAGE
WHERE  TABLE_SCHEMA = 'universidad'
  AND  REFERENCED_TABLE_NAME IS NOT NULL
ORDER  BY TABLE_NAME;


-- =====================================================================
-- PASO 8. MODIFICAR TABLAS CON ALTER TABLE
-- =====================================================================
-- Agregar una columna
ALTER TABLE estudiantes ADD COLUMN telefono VARCHAR(15) AFTER email;

-- Cambiar el tipo/tamaño de una columna
ALTER TABLE docentes MODIFY COLUMN titulo VARCHAR(120);

-- Renombrar una columna
ALTER TABLE estudiantes RENAME COLUMN telefono TO celular;
ALTER TABLE estudiantes RENAME COLUMN celular TO telefono;   -- la regresamos

-- Agregar una clave foránea DESPUÉS de crear la tabla
CREATE TABLE aulas (
    id_aula    INT AUTO_INCREMENT PRIMARY KEY,
    nombre     VARCHAR(20) NOT NULL UNIQUE,
    capacidad  SMALLINT    NOT NULL
);
ALTER TABLE cursos ADD COLUMN id_aula INT;
ALTER TABLE cursos
    ADD CONSTRAINT fk_cursos_aulas
    FOREIGN KEY (id_aula) REFERENCES aulas (id_aula);

DESCRIBE cursos;


-- =====================================================================
-- PASO 9. INSERTAR DATOS (INSERT INTO)
--         Regla: primero las tablas PADRE, luego las HIJAS
--         carreras, docentes, aulas -> estudiantes, cursos -> matriculas
-- =====================================================================

-- 9.1 Una fila, indicando las columnas (forma recomendada)
INSERT INTO carreras (codigo, nombre, duracion)
VALUES ('TSDS', 'Desarrollo de Software', 5);
--  id_carrera  -> lo genera AUTO_INCREMENT (1)
--  modalidad   -> toma el DEFAULT 'Presencial'
--  activa      -> toma el DEFAULT TRUE
--  creada_en   -> toma la fecha y hora actual

SELECT * FROM carreras;

-- 9.2 Varias filas en una sola sentencia
INSERT INTO carreras (codigo, nombre, modalidad, duracion) VALUES
    ('TRED', 'Redes y Telecomunicaciones', 'Presencial',     5),
    ('TCON', 'Contabilidad',               'Semipresencial', 5),
    ('TDIS', 'Diseño Gráfico',             'En línea',       4);

INSERT INTO docentes (cedula, nombres, apellidos, email, titulo, sueldo) VALUES
    ('1100000001', 'María',  'Torres',    'mtorres@instituto.edu.ec',   'Mgs. Ingeniería de Software', 1850.00),
    ('1100000002', 'Carlos', 'Jaramillo', 'cjaramillo@instituto.edu.ec','Ing. Sistemas',               1500.00),
    ('1100000003', 'Ana',    'Ochoa',     'aochoa@instituto.edu.ec',    'Mgs. Ciencia de Datos',       1850.00),
    ('1100000004', 'Pedro',  'Castillo',  'pcastillo@instituto.edu.ec', 'Ing. Redes',                  1500.00);

INSERT INTO aulas (nombre, capacidad) VALUES
    ('Lab-1', 30), ('Lab-2', 25), ('A-101', 40);

-- 9.3 Tabla hija: el id_carrera DEBE existir en carreras
INSERT INTO estudiantes (cedula, nombres, apellidos, email, telefono, fecha_nac, genero, ciudad, id_carrera) VALUES
    ('1101111111','Luis',    'Pérez',    'lperez@mail.com',    '0991111111','2003-04-12','M','Loja',      1),
    ('1102222222','Andrea',  'González', 'agonzalez@mail.com', '0992222222','2004-07-30','F','Loja',      1),
    ('1103333333','Jorge',   'Ramírez',  'jramirez@mail.com',  NULL,        '2002-11-05','M','Zamora',    1),
    ('1104444444','Valeria', 'Castro',   'vcastro@mail.com',   '0994444444','2005-01-20','F','Catamarca', 2),
    ('1105555555','Diego',   'Armijos',  NULL,                 '0995555555','2003-09-15','M','Loja',      2),
    ('1106666666','Camila',  'Herrera',  'cherrera@mail.com',  NULL,        '2004-03-08','F','Cuenca',    3);

-- 9.4 Sin indicar ciudad: toma el DEFAULT 'Loja'. Sin carrera: queda NULL
INSERT INTO estudiantes (cedula, nombres, apellidos, fecha_nac)
VALUES ('1107777777', 'Mateo', 'Sarango', '2001-12-25');

INSERT INTO cursos (codigo, nombre, creditos, id_docente, id_aula) VALUES
    ('BD101', 'Base de Datos',          4, 1, 1),
    ('BD201', 'Base de Datos Avanzada', 5, 1, 1),
    ('PR101', 'Programación I',         5, 2, 2),
    ('RD101', 'Fundamentos de Redes',   4, 4, 3),
    ('ES101', 'Estadística',            3, 3, 3);

-- 9.5 Tabla intermedia N:M (usa los id de estudiantes y cursos)
INSERT INTO matriculas (id_estudiante, id_curso, periodo, nota) VALUES
    (1, 1, '2026-1', 8.50), (1, 3, '2026-1', 9.00), (1, 2, '2026-2', NULL),
    (2, 1, '2026-1', 9.50), (2, 3, '2026-1', 7.25), (2, 2, '2026-2', NULL),
    (3, 1, '2026-1', 6.00), (3, 2, '2026-2', NULL),
    (4, 4, '2026-1', 8.00), (4, 5, '2026-1', 7.00),
    (5, 4, '2026-1', 6.75),
    (6, 5, '2026-1', 8.80);

-- 9.6 Relación 1:1
INSERT INTO fichas_medicas (id_estudiante, tipo_sangre, alergias) VALUES
    (1, 'O+', NULL),
    (2, 'A+', 'Penicilina'),
    (4, 'O-', 'Polen');

-- 9.7 Obtener el id recién generado con LAST_INSERT_ID()
INSERT INTO estudiantes (cedula, nombres, apellidos, id_carrera)
VALUES ('1108888888', 'Sofía', 'Vega', 1);
SELECT LAST_INSERT_ID() AS id_de_sofia;              -- 8

INSERT INTO matriculas (id_estudiante, id_curso, periodo)
VALUES (LAST_INSERT_ID(), 2, '2026-2');

-- 9.8 Insertar a partir de una consulta (INSERT ... SELECT)
--     Matricular en Estadística (2026-2) a todos los de Redes (carrera 2)
INSERT INTO matriculas (id_estudiante, id_curso, periodo)
SELECT id_estudiante, 5, '2026-2'
FROM   estudiantes
WHERE  id_carrera = 2;


-- =====================================================================
-- PASO 10. ERRORES COMUNES (quitar el "-- " de una línea y ejecutarla)
-- =====================================================================
-- ERROR 1062 Duplicate entry: la cédula ya existe (UNIQUE)
-- INSERT INTO estudiantes (cedula, nombres, apellidos) VALUES ('1101111111','Otro','Pérez');

-- ERROR 1452 Cannot add or update a child row: la carrera 99 no existe (FK)
-- INSERT INTO estudiantes (cedula, nombres, apellidos, id_carrera) VALUES ('1109999999','Ana','Ruiz',99);

-- ERROR 1048 Column 'nombres' cannot be null (NOT NULL)
-- INSERT INTO estudiantes (cedula, nombres, apellidos) VALUES ('1109999998', NULL, 'Ruiz');

-- ERROR 3819 Check constraint is violated: la nota debe estar entre 0 y 10 (CHECK)
-- INSERT INTO matriculas (id_estudiante, id_curso, periodo, nota) VALUES (5, 5, '2026-1', 12);

-- ERROR 1406 Data too long: la cédula tiene más de 10 caracteres
-- INSERT INTO estudiantes (cedula, nombres, apellidos) VALUES ('110999999999','Ana','Ruiz');

-- ERROR 1265 Data truncated: 'Nocturna' no es un valor del ENUM
-- INSERT INTO carreras (codigo, nombre, modalidad, duracion) VALUES ('TXXX','Prueba','Nocturna',4);

-- ERROR 1451 Cannot delete or update a parent row: el docente 1 tiene cursos (RESTRICT)
-- DELETE FROM docentes WHERE id_docente = 1;


-- =====================================================================
-- PASO 11. COMPROBAR LOS DATOS Y LAS RELACIONES
-- =====================================================================
SELECT * FROM carreras;
SELECT * FROM estudiantes;
SELECT * FROM matriculas;

-- ¿Cuántas filas tiene cada tabla?
SELECT 'carreras' AS tabla, COUNT(*) AS filas FROM carreras
UNION ALL SELECT 'docentes',       COUNT(*) FROM docentes
UNION ALL SELECT 'estudiantes',    COUNT(*) FROM estudiantes
UNION ALL SELECT 'cursos',         COUNT(*) FROM cursos
UNION ALL SELECT 'matriculas',     COUNT(*) FROM matriculas
UNION ALL SELECT 'fichas_medicas', COUNT(*) FROM fichas_medicas
UNION ALL SELECT 'aulas',          COUNT(*) FROM aulas;

-- Seguir la relación 1:N  (estudiante -> carrera)
SELECT e.nombres, e.apellidos, c.nombre AS carrera
FROM   estudiantes e
LEFT JOIN carreras c ON e.id_carrera = c.id_carrera;

-- Seguir la relación N:M  (estudiante -> matrícula -> curso)
SELECT e.nombres, e.apellidos, cu.nombre AS curso, m.periodo, m.nota
FROM   matriculas m
JOIN   estudiantes e ON m.id_estudiante = e.id_estudiante
JOIN   cursos cu     ON m.id_curso      = cu.id_curso
ORDER  BY e.apellidos, m.periodo;


-- =====================================================================
-- PASO 12. VER CÓMO ACTÚAN ON DELETE CASCADE y SET NULL
-- =====================================================================
-- CASCADE: Camila (id 6) tiene 1 matrícula. Al borrarla, su matrícula
-- se elimina sola.
SELECT COUNT(*) AS matriculas_de_camila FROM matriculas WHERE id_estudiante = 6;  -- 1
DELETE FROM estudiantes WHERE id_estudiante = 6;
SELECT COUNT(*) AS matriculas_de_camila FROM matriculas WHERE id_estudiante = 6;  -- 0

-- SET NULL: Diseño Gráfico (id 4) no tiene estudiantes; le asignamos uno
-- y luego borramos la carrera: el estudiante queda con id_carrera = NULL
UPDATE estudiantes SET id_carrera = 4 WHERE id_estudiante = 7;
DELETE FROM carreras WHERE id_carrera = 4;
SELECT nombres, apellidos, id_carrera FROM estudiantes WHERE id_estudiante = 7;  -- NULL


-- =====================================================================
-- PASO 13. PRÁCTICA PARA LOS ESTUDIANTES
-- =====================================================================
-- Diseñar y crear la base "biblioteca":
--   a) autores (id, nombres, nacionalidad)
--   b) libros  (id, isbn UNIQUE, titulo, anio, id_autor FK)       -> 1:N
--   c) socios  (id, cedula UNIQUE, nombres, email)
--   d) prestamos (id, id_libro FK, id_socio FK, fecha_prestamo,
--                 fecha_devolucion)                               -> N:M
--   e) Insertar al menos 3 autores, 5 libros, 3 socios y 4 préstamos.
--   f) Provocar a propósito un error 1452 y explicar por qué ocurre.
-- FIN DEL SCRIPT
