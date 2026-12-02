-- Base "universidad" (MySQL 8) para el Laboratorio SQL.
-- Igual que los scripts de clase: carreras, docentes, estudiantes, cursos, matriculas, auditoria_notas.
CREATE TABLE carreras (
    id_carrera   INT          AUTO_INCREMENT,
    codigo       CHAR(4)      NOT NULL,
    nombre       VARCHAR(80)  NOT NULL,
    modalidad    ENUM('Presencial','Semipresencial','En línea') NOT NULL DEFAULT 'Presencial',
    duracion     TINYINT      NOT NULL CHECK (duracion BETWEEN 1 AND 10),
    activa       BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_carreras        PRIMARY KEY (id_carrera),
    CONSTRAINT uq_carreras_codigo UNIQUE (codigo)
);
CREATE TABLE docentes (
    id_docente   INT          AUTO_INCREMENT PRIMARY KEY,
    cedula       CHAR(10)     NOT NULL UNIQUE,
    nombres      VARCHAR(60)  NOT NULL,
    apellidos    VARCHAR(60)  NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    titulo       VARCHAR(80),
    sueldo       DECIMAL(8,2) CHECK (sueldo > 0)
);
CREATE TABLE estudiantes (
    id_estudiante INT          AUTO_INCREMENT PRIMARY KEY,
    cedula        CHAR(10)     NOT NULL UNIQUE,
    nombres       VARCHAR(60)  NOT NULL,
    apellidos     VARCHAR(60)  NOT NULL,
    email         VARCHAR(100) UNIQUE,
    fecha_nac     DATE,
    genero        ENUM('F','M','Otro'),
    ciudad        VARCHAR(50)  NOT NULL DEFAULT 'Loja',
    id_carrera    INT,
    CONSTRAINT fk_estudiantes_carreras FOREIGN KEY (id_carrera)
        REFERENCES carreras (id_carrera) ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE TABLE cursos (
    id_curso     INT          AUTO_INCREMENT PRIMARY KEY,
    codigo       VARCHAR(10)  NOT NULL UNIQUE,
    nombre       VARCHAR(80)  NOT NULL,
    creditos     TINYINT      NOT NULL CHECK (creditos BETWEEN 1 AND 6),
    id_docente   INT,
    CONSTRAINT fk_cursos_docentes FOREIGN KEY (id_docente)
        REFERENCES docentes (id_docente) ON DELETE RESTRICT
);
CREATE TABLE matriculas (
    id_matricula  INT          AUTO_INCREMENT PRIMARY KEY,
    id_estudiante INT          NOT NULL,
    id_curso      INT          NOT NULL,
    periodo       VARCHAR(10)  NOT NULL,
    fecha         DATE         NOT NULL DEFAULT (CURRENT_DATE),
    nota          DECIMAL(4,2) CHECK (nota BETWEEN 0 AND 10),
    CONSTRAINT fk_matriculas_estudiantes FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes (id_estudiante) ON DELETE CASCADE,
    CONSTRAINT fk_matriculas_cursos FOREIGN KEY (id_curso)
        REFERENCES cursos (id_curso) ON DELETE RESTRICT,
    CONSTRAINT uq_matricula UNIQUE (id_estudiante, id_curso, periodo)
);
CREATE TABLE auditoria_notas (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    id_matricula  INT,
    nota_anterior DECIMAL(4,2),
    nota_nueva    DECIMAL(4,2),
    usuario       VARCHAR(100),
    fecha         DATETIME DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO carreras (codigo, nombre, modalidad, duracion, activa) VALUES
    ('TSDS', 'Desarrollo de Software',     'Presencial',     5, TRUE),
    ('TRED', 'Redes y Telecomunicaciones', 'Presencial',     5, TRUE),
    ('TCON', 'Contabilidad',               'Semipresencial', 5, TRUE),
    ('TDIS', 'Diseño Gráfico',             'En línea',       4, FALSE);
INSERT INTO docentes (cedula, nombres, apellidos, email, titulo, sueldo) VALUES
    ('1100000001', 'María',  'Torres',    'mtorres@instituto.edu.ec',   'Mgs. Ingeniería de Software', 1850.00),
    ('1100000002', 'Carlos', 'Jaramillo', 'cjaramillo@instituto.edu.ec','Ing. Sistemas',               1500.00),
    ('1100000003', 'Ana',    'Ochoa',     'aochoa@instituto.edu.ec',    'Mgs. Ciencia de Datos',       1850.00),
    ('1100000004', 'Pedro',  'Castillo',  'pcastillo@instituto.edu.ec', 'Ing. Redes',                  1500.00);
INSERT INTO estudiantes (cedula, nombres, apellidos, email, fecha_nac, genero, ciudad, id_carrera) VALUES
    ('1101111111','Luis',    'Pérez',    'lperez@mail.com',    '2003-04-12','M','Loja',      1),
    ('1102222222','Andrea',  'González', 'agonzalez@mail.com', '2004-07-30','F','Loja',      1),
    ('1103333333','Jorge',   'Ramírez',  'jramirez@mail.com',  '2002-11-05','M','Zamora',    1),
    ('1104444444','Valeria', 'Castro',   'vcastro@mail.com',   '2005-01-20','F','Catamarca', 2),
    ('1105555555','Diego',   'Armijos',  NULL,                 '2003-09-15','M','Loja',      2),
    ('1106666666','Camila',  'Herrera',  'cherrera@mail.com',  '2004-03-08','F','Cuenca',    3);
INSERT INTO estudiantes (cedula, nombres, apellidos, fecha_nac)
VALUES ('1107777777', 'Mateo', 'Sarango', '2001-12-25');
INSERT INTO cursos (codigo, nombre, creditos, id_docente) VALUES
    ('BD101', 'Base de Datos',          4, 1),
    ('BD201', 'Base de Datos Avanzada', 5, 1),
    ('PR101', 'Programación I',         5, 2),
    ('RD101', 'Fundamentos de Redes',   4, 4),
    ('ES101', 'Estadística',            3, 3);
INSERT INTO matriculas (id_estudiante, id_curso, periodo, nota) VALUES
    (1, 1, '2026-1', 8.50), (1, 3, '2026-1', 9.00), (1, 2, '2026-2', NULL),
    (2, 1, '2026-1', 9.50), (2, 3, '2026-1', 7.25), (2, 2, '2026-2', NULL),
    (3, 1, '2026-1', 6.00), (3, 2, '2026-2', NULL),
    (4, 4, '2026-1', 8.00), (4, 5, '2026-1', 7.00),
    (5, 4, '2026-1', 6.75),
    (6, 5, '2026-1', 8.80);
