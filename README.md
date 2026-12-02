# BDA Clases

Material de la materia **Base de Datos Avanzada**: un laboratorio web para practicar SQL en **MySQL 8** y los scripts y presentaciones de clase.

## Laboratorio SQL (`laboratorio-sql/`)

Página web donde los formularios ya están hechos y el alumno **programa los botones** escribiendo el SQL que cada uno ejecuta. Todo corre sobre MySQL real, con la base `universidad` de los scripts de clase.

- 9 pestañas y 30 botones en 5 niveles: CRUD, integridad, JOIN, GROUP BY y HAVING, subconsultas, vistas, índices (EXPLAIN), triggers, transacciones, procedimientos almacenados y funciones.
- Los campos del formulario se usan como parámetros (`:cedula`, `:periodo`). El servidor los envía con `PDO::prepare()`, nunca concatenados.
- **Una base por alumno:** cada navegador recibe su propia base `lab_xxxxxxxxxx`, que se crea con los datos de ejemplo la primera vez y se puede reiniciar con un botón.
- **Autocorrección en el servidor:** "Comprobar" ejecuta la solución del alumno y la del docente en bases temporales limpias (que se borran al terminar), con casos de prueba ocultos, y compara resultados o el estado final de las tablas. Las soluciones están en `tareas.php` y no se ven desde el navegador.
- **Reto de inyección SQL:** un botón inseguro que concatena texto filtra los datos de los docentes con `' OR '1'='1' #`; el alumno programa la versión segura.
- Los triggers, procedimientos y funciones se escriben como en MySQL. `DELIMITER` no hace falta, pero se acepta si el alumno lo copia de Workbench.
- Errores de MySQL traducidos al español con su número (1062, 1452, 3819, 1644…).

### Archivos

| Archivo | Para qué sirve |
| --- | --- |
| `index.html` | La página: formularios, editor, consola y resultados |
| `api.php` | Ejecuta el SQL del alumno, corrige y reinicia su base |
| `tareas.php` | Los ejercicios con su solución, casos de prueba y pistas |
| `seed.sql` | Esquema y datos de ejemplo de `universidad` (MySQL 8) |
| `config.php` | Servidor, usuario y contraseña de MySQL |
| `docker-compose.yml`, `Dockerfile` | Opción con MySQL 8 y PHP en contenedores |

### Cómo ponerlo en marcha

La forma recomendada es **Docker**: levanta MySQL 8.4 oficial y PHP 8.3 + Apache idénticos en cualquier PC.

**Opción recomendada: Docker**

1. Instala [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows, macOS o Linux) y ábrelo.
2. Descarga este repositorio (botón **Code → Download ZIP**, o `git clone https://github.com/ferleon82/BDA_Clases.git`).
3. En una terminal, dentro de la carpeta `laboratorio-sql`:

   ```bash
   docker compose up -d
   ```

4. Espera unos segundos a que MySQL arranque la primera vez y abre `http://localhost:8080`.

Para apagarlo: `docker compose down`. Los datos quedan en el volumen `datos`; para empezar de cero: `docker compose down -v`. La contraseña de root de MySQL es `labsql` (cámbiala en `docker-compose.yml` si el equipo está en red). Para entrar a MySQL desde la terminal: `docker compose exec db mysql -uroot -plabsql`.

Para que los alumnos de un laboratorio usen un solo equipo como servidor, abre `http://IP-DEL-EQUIPO:8080` desde las otras PC; cada navegador recibe su propia base.

**Otra opción: Apache/PHP + MySQL 8 instalados en la PC**

Necesita **PHP 8 con `pdo_mysql`** y **MySQL 8**. Ojo: XAMPP trae MariaDB, no MySQL.

1. Instala MySQL Community Server 8 (puerto 3306) y XAMPP solo para Apache y PHP. Si XAMPP tiene su MySQL/MariaDB, no lo inicies.
2. Copia la carpeta `laboratorio-sql` en `C:\xampp\htdocs\`.
3. Pon el usuario y la contraseña de MySQL en `config.php`.
4. Abre `http://localhost/laboratorio-sql/`.

**Otra opción: servidor del instituto o hosting con PHP + MySQL 8**

Sube la carpeta y crea un usuario MySQL que solo pueda tocar las bases del laboratorio:

```sql
CREATE USER 'lab'@'localhost' IDENTIFIED BY 'una-clave-segura';
GRANT ALL PRIVILEGES ON `lab\_%`.* TO 'lab'@'localhost';
```

y ponlo en `config.php`. Como MySQL 8 tiene el registro binario activo, un usuario sin privilegio SUPER no puede crear triggers ni funciones hasta que el administrador ejecute (y lo deje en `my.cnf` como `log_bin_trust_function_creators = 1`):

```sql
SET GLOBAL log_bin_trust_function_creators = 1;
```

Con el usuario `root` (Docker o instalación local) no hace falta.

Para borrar las bases de alumnos de un semestre anterior:

```sql
SELECT CONCAT('DROP DATABASE `', SCHEMA_NAME, '`;') FROM information_schema.SCHEMATA WHERE SCHEMA_NAME LIKE 'lab\_%';
```

> GitHub Pages no sirve para este laboratorio porque solo publica archivos estáticos y no ejecuta PHP ni MySQL.

### Agregar ejercicios

Cada botón es una entrada de `tareas.php`:

```php
'c2' => ['form'=>'carreras','btn'=>'Buscar por código','lvl'=>1,'kind'=>'q',
  'task'=>'Muestra todas las columnas de la carrera cuyo código está en el formulario.',
  'sol'=>'SELECT * FROM carreras WHERE codigo = :codigo',
  'cases'=>[['codigo'=>'TSDS'],['codigo'=>'TRED'],['codigo'=>'XXXX']],
  'hints'=>['SELECT * FROM carreras WHERE …']],
```

- `kind`: `q` (consulta, compara filas), `m` (INSERT/UPDATE/DELETE, compara el resultado de `check`), `ddl` (crea vistas, índices, triggers, procedimientos o funciones; `act` son sentencias que se ejecutan después para probarlos y `check` lo que se compara), `plan` (EXPLAIN que debe usar el índice `index`).
- `cases`: valores de prueba del formulario. Usar varios evita que pasen soluciones con valores fijos.
- `setup`: SQL que se ejecuta antes (por ejemplo, crear la vista que el ejercicio consulta).
- Los formularios están en el arreglo `FORMS` de `index.html`.

Todas las soluciones se probaron contra MySQL 8.0, con usuario root y con un usuario limitado a `lab\_%`.

## Plan por fases

1. **Laboratorio (esta página):** los alumnos programan los botones en SQL y la página los corrige.
2. **Botones en PHP:** los mismos formularios, pero el alumno escribe también el archivo PHP de cada botón con `PDO::prepare()` y `execute()`.
3. **Proyecto final:** cada grupo diseña su esquema y sus formularios.

## Materiales de clase (`materiales/`)

- `repaso-sql-mysql/`: scripts `.sql` y presentaciones de la base `universidad` (MySQL 8).
- `infografia-bda/`: infografía de la materia.
