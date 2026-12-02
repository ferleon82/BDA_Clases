-- =====================================================================
--  BASE DE DATOS AVANZADA - REPASO GENERAL DE SQL (MySQL 8)
--  Script para ejecutar en MySQL Workbench
--
--  Cómo usarlo:
--    * Ejecutar TODO el script:          Ctrl + Shift + Enter  (rayo)
--    * Ejecutar SOLO la sentencia actual: Ctrl + Enter          (rayo con cursor)
--  El script se puede volver a correr desde el inicio cuantas veces se quiera:
--  borra y recrea la base de datos "universidad".
-- =====================================================================

-- Workbench trae activado el "modo seguro" que bloquea UPDATE/DELETE
-- sin clave primaria en el WHERE. Lo desactivamos solo para esta sesión.
SET SQL_SAFE_UPDATES = 0;

-- =====================================================================
-- 1. DDL: CREAR LA BASE DE DATOS Y LAS TABLAS
-- =====================================================================
DROP DATABASE IF EXISTS universidad;
CREATE DATABASE universidad CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;
USE universidad;

CREATE TABLE carreras (
    id_carrera   INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(80)  NOT NULL UNIQUE,
    facultad     VARCHAR(80)  NOT NULL
);

CREATE TABLE estudiantes (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    cedula        CHAR(10)     NOT NULL UNIQUE,
    nombres       VARCHAR(60)  NOT NULL,
    apellidos     VARCHAR(60)  NOT NULL,
    email         VARCHAR(100),
    fecha_nac     DATE,
    ciudad        VARCHAR(50)  DEFAULT 'Loja',
    id_carrera    INT,
    CONSTRAINT fk_est_carrera FOREIGN KEY (id_carrera)
        REFERENCES carreras(id_carrera)
);

CREATE TABLE docentes (
    id_docente   INT AUTO_INCREMENT PRIMARY KEY,
    nombres      VARCHAR(60)  NOT NULL,
    apellidos    VARCHAR(60)  NOT NULL,
    titulo       VARCHAR(80)
);

CREATE TABLE cursos (
    id_curso     INT AUTO_INCREMENT PRIMARY KEY,
    codigo       VARCHAR(10)  NOT NULL UNIQUE,
    nombre       VARCHAR(80)  NOT NULL,
    creditos     TINYINT      NOT NULL CHECK (creditos BETWEEN 1 AND 6),
    id_docente   INT,
    CONSTRAINT fk_curso_docente FOREIGN KEY (id_docente)
        REFERENCES docentes(id_docente)
);

CREATE TABLE matriculas (
    id_matricula  INT AUTO_INCREMENT PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_curso      INT NOT NULL,
    periodo       VARCHAR(10) NOT NULL,
    nota          DECIMAL(4,2) CHECK (nota BETWEEN 0 AND 10),
    CONSTRAINT fk_mat_est   FOREIGN KEY (id_estudiante) REFERENCES estudiantes(id_estudiante),
    CONSTRAINT fk_mat_curso FOREIGN KEY (id_curso)      REFERENCES cursos(id_curso),
    CONSTRAINT uq_mat UNIQUE (id_estudiante, id_curso, periodo)
);

-- ALTER TABLE: modificar una tabla existente
ALTER TABLE estudiantes ADD COLUMN telefono VARCHAR(15) AFTER email;
ALTER TABLE estudiantes MODIFY COLUMN ciudad VARCHAR(60) DEFAULT 'Loja';

-- Ver la estructura
SHOW TABLES;
DESCRIBE estudiantes;

-- =====================================================================
-- 2. DML: INSERTAR, ACTUALIZAR Y ELIMINAR DATOS
-- =====================================================================
INSERT INTO carreras (nombre, facultad) VALUES
 ('Desarrollo de Software',  'Tecnología'),
 ('Redes y Telecomunicaciones', 'Tecnología'),
 ('Contabilidad',            'Administración'),
 ('Diseño Gráfico',          'Artes');

INSERT INTO docentes (nombres, apellidos, titulo) VALUES
 ('María',  'Torres',   'Mgs. Ingeniería de Software'),
 ('Carlos', 'Jaramillo','Ing. Sistemas'),
 ('Ana',    'Ochoa',    'Mgs. Ciencia de Datos'),
 ('Pedro',  'Castillo', 'Ing. Redes');

INSERT INTO cursos (codigo, nombre, creditos, id_docente) VALUES
 ('BD101', 'Base de Datos',           4, 1),
 ('BD201', 'Base de Datos Avanzada',  5, 1),
 ('PR101', 'Programación I',          5, 2),
 ('RD101', 'Fundamentos de Redes',    4, 4),
 ('ES101', 'Estadística',             3, 3),
 ('WB101', 'Desarrollo Web',          4, NULL);   -- curso sin docente asignado

INSERT INTO estudiantes (cedula, nombres, apellidos, email, telefono, fecha_nac, ciudad, id_carrera) VALUES
 ('1101111111','Luis',    'Pérez',    'lperez@mail.com',   '0991111111','2003-04-12','Loja',     1),
 ('1102222222','Andrea',  'González', 'agonzalez@mail.com','0992222222','2004-07-30','Loja',     1),
 ('1103333333','Jorge',   'Ramírez',  'jramirez@mail.com', NULL,        '2002-11-05','Zamora',   1),
 ('1104444444','Valeria', 'Castro',   'vcastro@mail.com',  '0994444444','2005-01-20','Catamarca',2),
 ('1105555555','Diego',   'Armijos',  NULL,                '0995555555','2003-09-15','Loja',     2),
 ('1106666666','Camila',  'Herrera',  'cherrera@mail.com', NULL,        '2004-03-08','Cuenca',   3),
 ('1107777777','Mateo',   'Sarango',  'msarango@mail.com', '0997777777','2001-12-25','Loja',     1),
 ('1108888888','Sofía',   'Vega',     'svega@mail.com',    '0998888888','2005-06-02','Zamora',   NULL); -- sin carrera

INSERT INTO matriculas (id_estudiante, id_curso, periodo, nota) VALUES
 (1, 1, '2026-1', 8.50), (1, 3, '2026-1', 9.00), (1, 2, '2026-2', NULL),
 (2, 1, '2026-1', 9.50), (2, 3, '2026-1', 7.25), (2, 2, '2026-2', NULL),
 (3, 1, '2026-1', 6.00), (3, 3, '2026-1', 5.50),
 (4, 4, '2026-1', 8.00), (4, 5, '2026-1', 7.00),
 (5, 4, '2026-1', 6.75), (5, 5, '2026-1', 9.25),
 (6, 5, '2026-1', 8.80),
 (7, 1, '2026-1', 10.00),(7, 3, '2026-1', 9.75), (7, 2, '2026-2', NULL);

-- UPDATE: modificar registros (¡siempre con WHERE!)
UPDATE estudiantes SET email = 'darmijos@mail.com' WHERE cedula = '1105555555';
UPDATE matriculas  SET nota = nota + 0.50 WHERE id_curso = 3 AND nota <= 9.50;

-- DELETE: eliminar registros (¡siempre con WHERE!)
INSERT INTO estudiantes (cedula, nombres, apellidos) VALUES ('1109999999','Prueba','Borrar');
DELETE FROM estudiantes WHERE cedula = '1109999999';

-- =====================================================================
-- 3. SELECT BÁSICO: FILTRAR, ORDENAR, LIMITAR
-- =====================================================================
SELECT * FROM estudiantes;

SELECT nombres, apellidos, ciudad
FROM estudiantes
WHERE ciudad = 'Loja'
ORDER BY apellidos ASC;

-- Operadores: BETWEEN, IN, LIKE, IS NULL
SELECT nombres, apellidos, fecha_nac FROM estudiantes
WHERE fecha_nac BETWEEN '2003-01-01' AND '2004-12-31';

SELECT nombres, ciudad FROM estudiantes WHERE ciudad IN ('Zamora', 'Cuenca');

SELECT nombres, apellidos FROM estudiantes WHERE apellidos LIKE 'C%';

SELECT nombres, apellidos FROM estudiantes WHERE telefono IS NULL;

-- Alias, columnas calculadas y funciones
SELECT CONCAT(nombres, ' ', apellidos)              AS estudiante,
       TIMESTAMPDIFF(YEAR, fecha_nac, CURDATE())     AS edad,
       UPPER(ciudad)                                  AS ciudad
FROM estudiantes
ORDER BY edad DESC
LIMIT 3;

-- DISTINCT
SELECT DISTINCT ciudad FROM estudiantes;

-- =====================================================================
-- 4. JOINs: COMBINAR TABLAS
-- =====================================================================
-- INNER JOIN: solo coincidencias
SELECT e.nombres, e.apellidos, c.nombre AS carrera
FROM estudiantes e
INNER JOIN carreras c ON e.id_carrera = c.id_carrera;

-- LEFT JOIN: todos los estudiantes, aunque no tengan carrera
SELECT e.nombres, e.apellidos, IFNULL(c.nombre, '(sin carrera)') AS carrera
FROM estudiantes e
LEFT JOIN carreras c ON e.id_carrera = c.id_carrera;

-- RIGHT JOIN: todos los docentes, aunque no tengan cursos asignados
SELECT d.nombres AS docente, cu.nombre AS curso
FROM cursos cu
RIGHT JOIN docentes d ON cu.id_docente = d.id_docente;

-- JOIN de varias tablas: libreta de notas
SELECT CONCAT(e.nombres, ' ', e.apellidos) AS estudiante,
       cu.nombre                            AS curso,
       CONCAT(d.nombres, ' ', d.apellidos)  AS docente,
       m.periodo, m.nota
FROM matriculas m
JOIN estudiantes e ON m.id_estudiante = e.id_estudiante
JOIN cursos cu     ON m.id_curso      = cu.id_curso
LEFT JOIN docentes d ON cu.id_docente = d.id_docente
ORDER BY estudiante, m.periodo;

-- =====================================================================
-- 5. FUNCIONES DE AGREGACIÓN: GROUP BY y HAVING
-- =====================================================================
SELECT COUNT(*) AS total_estudiantes FROM estudiantes;

SELECT cu.nombre AS curso,
       COUNT(m.id_matricula) AS inscritos,
       ROUND(AVG(m.nota), 2) AS promedio,
       MAX(m.nota)           AS nota_max,
       MIN(m.nota)           AS nota_min
FROM cursos cu
LEFT JOIN matriculas m ON cu.id_curso = m.id_curso
GROUP BY cu.id_curso, cu.nombre
ORDER BY promedio DESC;

-- HAVING: filtrar grupos (WHERE filtra filas, HAVING filtra grupos)
SELECT ciudad, COUNT(*) AS cantidad
FROM estudiantes
GROUP BY ciudad
HAVING COUNT(*) >= 2;

SELECT c.nombre AS carrera, SUM(cu.creditos) AS creditos_tomados
FROM matriculas m
JOIN estudiantes e ON m.id_estudiante = e.id_estudiante
JOIN carreras c    ON e.id_carrera    = c.id_carrera
JOIN cursos cu     ON m.id_curso      = cu.id_curso
GROUP BY c.nombre;

-- =====================================================================
-- 6. SUBCONSULTAS
-- =====================================================================
-- Escalar: estudiantes con nota mayor al promedio general
SELECT e.nombres, e.apellidos, m.nota
FROM matriculas m
JOIN estudiantes e ON m.id_estudiante = e.id_estudiante
WHERE m.nota > (SELECT AVG(nota) FROM matriculas);

-- Con IN: estudiantes matriculados en Base de Datos Avanzada
SELECT nombres, apellidos FROM estudiantes
WHERE id_estudiante IN (
    SELECT m.id_estudiante FROM matriculas m
    JOIN cursos c ON m.id_curso = c.id_curso
    WHERE c.codigo = 'BD201'
);

-- Con NOT EXISTS: cursos sin ningún estudiante matriculado
SELECT codigo, nombre FROM cursos c
WHERE NOT EXISTS (SELECT 1 FROM matriculas m WHERE m.id_curso = c.id_curso);

-- En el FROM (tabla derivada): promedio por estudiante y su clasificación
SELECT t.estudiante, t.promedio,
       CASE WHEN t.promedio >= 9 THEN 'Excelente'
            WHEN t.promedio >= 7 THEN 'Aprobado'
            ELSE 'En riesgo' END AS estado
FROM (
    SELECT CONCAT(e.nombres, ' ', e.apellidos) AS estudiante,
           ROUND(AVG(m.nota), 2) AS promedio
    FROM matriculas m
    JOIN estudiantes e ON m.id_estudiante = e.id_estudiante
    WHERE m.nota IS NOT NULL
    GROUP BY e.id_estudiante, e.nombres, e.apellidos
) AS t
ORDER BY t.promedio DESC;

-- Bonus MySQL 8: CTE (WITH) y función de ventana RANK()
WITH promedios AS (
    SELECT id_estudiante, AVG(nota) AS promedio
    FROM matriculas WHERE nota IS NOT NULL
    GROUP BY id_estudiante
)
SELECT e.nombres, e.apellidos, ROUND(p.promedio, 2) AS promedio,
       RANK() OVER (ORDER BY p.promedio DESC) AS puesto
FROM promedios p
JOIN estudiantes e ON e.id_estudiante = p.id_estudiante;

-- =====================================================================
-- 7. VISTAS
-- =====================================================================
CREATE OR REPLACE VIEW v_libreta AS
SELECT e.cedula,
       CONCAT(e.nombres, ' ', e.apellidos) AS estudiante,
       cu.codigo, cu.nombre AS curso, m.periodo, m.nota
FROM matriculas m
JOIN estudiantes e ON m.id_estudiante = e.id_estudiante
JOIN cursos cu     ON m.id_curso      = cu.id_curso;

-- Una vista se consulta como una tabla
SELECT * FROM v_libreta WHERE periodo = '2026-1' ORDER BY nota DESC;
SELECT curso, ROUND(AVG(nota),2) AS promedio FROM v_libreta GROUP BY curso;

-- =====================================================================
-- 8. ÍNDICES
-- =====================================================================
-- Antes del índice: observar el plan (type = ALL => recorre toda la tabla)
EXPLAIN SELECT * FROM estudiantes WHERE apellidos = 'Castro';

CREATE INDEX idx_est_apellidos ON estudiantes (apellidos);

-- Después del índice: type = ref, key = idx_est_apellidos
EXPLAIN SELECT * FROM estudiantes WHERE apellidos = 'Castro';

SHOW INDEX FROM estudiantes;

-- =====================================================================
-- 9. TRANSACCIONES (ACID)
-- =====================================================================
-- Caso 1: ROLLBACK deshace los cambios
START TRANSACTION;
    UPDATE matriculas SET nota = 0 WHERE periodo = '2026-1';
    SELECT COUNT(*) AS notas_en_cero FROM matriculas WHERE nota = 0;  -- se ven en 0
ROLLBACK;
SELECT COUNT(*) AS notas_en_cero_despues FROM matriculas WHERE nota = 0;  -- vuelven a su valor

-- Caso 2: COMMIT confirma los cambios
START TRANSACTION;
    INSERT INTO estudiantes (cedula, nombres, apellidos, ciudad, id_carrera)
    VALUES ('1110000000', 'Nicole', 'Paredes', 'Loja', 1);
    INSERT INTO matriculas (id_estudiante, id_curso, periodo)
    VALUES (LAST_INSERT_ID(), 2, '2026-2');
COMMIT;
SELECT * FROM v_libreta WHERE cedula = '1110000000';

-- =====================================================================
-- 10. PROCEDIMIENTOS ALMACENADOS
--     (DELIMITER cambia el fin de sentencia para poder usar ; dentro)
-- =====================================================================
DROP PROCEDURE IF EXISTS sp_notas_estudiante;
DELIMITER $$
CREATE PROCEDURE sp_notas_estudiante(IN p_cedula CHAR(10))
BEGIN
    SELECT curso, periodo, nota
    FROM v_libreta
    WHERE cedula = p_cedula
    ORDER BY periodo;
END $$
DELIMITER ;

CALL sp_notas_estudiante('1101111111');

-- Procedimiento con parámetro de salida
DROP PROCEDURE IF EXISTS sp_promedio_curso;
DELIMITER $$
CREATE PROCEDURE sp_promedio_curso(IN p_codigo VARCHAR(10), OUT p_promedio DECIMAL(4,2))
BEGIN
    SELECT AVG(m.nota) INTO p_promedio
    FROM matriculas m JOIN cursos c ON m.id_curso = c.id_curso
    WHERE c.codigo = p_codigo;
END $$
DELIMITER ;

CALL sp_promedio_curso('BD101', @prom);
SELECT @prom AS promedio_BD101;

-- =====================================================================
-- 11. TRIGGERS (DISPARADORES)
-- =====================================================================
-- Tabla de auditoría: registra cada cambio de nota
CREATE TABLE auditoria_notas (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    id_matricula  INT,
    nota_anterior DECIMAL(4,2),
    nota_nueva    DECIMAL(4,2),
    usuario       VARCHAR(100),
    fecha         DATETIME DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS trg_auditar_nota;
DELIMITER $$
CREATE TRIGGER trg_auditar_nota
AFTER UPDATE ON matriculas
FOR EACH ROW
BEGIN
    IF NOT (OLD.nota <=> NEW.nota) THEN
        INSERT INTO auditoria_notas (id_matricula, nota_anterior, nota_nueva, usuario)
        VALUES (OLD.id_matricula, OLD.nota, NEW.nota, CURRENT_USER());
    END IF;
END $$
DELIMITER ;

-- Trigger de validación: BEFORE INSERT
DROP TRIGGER IF EXISTS trg_validar_nota;
DELIMITER $$
CREATE TRIGGER trg_validar_nota
BEFORE INSERT ON matriculas
FOR EACH ROW
BEGIN
    IF NEW.nota IS NOT NULL AND (NEW.nota < 0 OR NEW.nota > 10) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La nota debe estar entre 0 y 10';
    END IF;
END $$
DELIMITER ;

-- Probar el trigger de auditoría: asentar notas del periodo 2026-2
UPDATE matriculas SET nota = 8.75 WHERE id_estudiante = 1 AND id_curso = 2 AND periodo = '2026-2';
UPDATE matriculas SET nota = 9.10 WHERE id_estudiante = 2 AND id_curso = 2 AND periodo = '2026-2';
SELECT * FROM auditoria_notas;

-- Probar el trigger de validación (descomentar: debe dar ERROR 1644)
-- INSERT INTO matriculas (id_estudiante, id_curso, periodo, nota) VALUES (3, 5, '2026-2', 15);

-- =====================================================================
-- 12. RETO PARA LOS ESTUDIANTES
-- =====================================================================
-- a) Listar las carreras con su número de estudiantes (incluir las que tienen 0).
-- b) Mostrar el docente cuyo curso tiene el promedio más alto.
-- c) Crear una vista v_en_riesgo con los estudiantes de promedio menor a 7.
-- d) Crear un procedimiento sp_matricular(cedula, codigo_curso, periodo).

SET SQL_SAFE_UPDATES = 1;  -- restaurar el modo seguro de Workbench
-- FIN DEL SCRIPT
