# BDA Clases

Material de la materia **Base de Datos Avanzada**: un laboratorio web para practicar SQL y los scripts y presentaciones de clase.

## Laboratorio SQL (`laboratorio-sql/`)

Página web donde los formularios ya están hechos y el alumno **programa los botones** escribiendo el SQL que cada uno ejecuta. La base de datos `universidad` corre dentro del navegador (SQLite con [sql.js](https://github.com/sql-js/sql.js)), así que no necesita servidor ni instalación.

- 9 pestañas y 26 botones en 5 niveles: CRUD, integridad, JOIN, GROUP BY y HAVING, subconsultas, vistas, índices, triggers y transacciones.
- Los campos del formulario se usan como parámetros (`:cedula`, `:periodo`), nunca concatenados.
- **Autocorrección:** "Comprobar" ejecuta la solución del alumno y la del docente sobre una copia limpia de la base, con casos de prueba ocultos, y compara resultados o el estado final de las tablas.
- **Reto de inyección SQL:** un botón inseguro que concatena texto filtra los datos de los docentes; el alumno programa la versión segura.
- Procedimientos almacenados y funciones no existen en SQLite: hay una pestaña de referencia para practicarlos en MySQL (fase 2).
- El progreso de cada alumno se guarda en su navegador.

### Publicarlo con GitHub Pages

1. En el repositorio: **Settings → Pages**.
2. En *Build and deployment*, elegir **Deploy from a branch**, rama `main`, carpeta `/ (root)`, y guardar.
3. En uno o dos minutos queda en `https://ferleon82.github.io/BDA_Clases/` (la raíz redirige al laboratorio).

Para probarlo en local hace falta un servidor (el motor `.wasm` no carga con `file://`):

```bash
cd laboratorio-sql
python3 -m http.server 8000
# abrir http://localhost:8000
```

### Agregar ejercicios

Cada botón es un objeto del arreglo `TAREAS` en `laboratorio-sql/index.html`:

```js
{id:'c2', form:'carreras', btn:'Buscar por código', lvl:1, kind:'q',
 task:'Muestra todas las columnas de la carrera cuyo código está en el formulario.',
 sol:'SELECT * FROM carreras WHERE codigo = :codigo',
 cases:[{codigo:'TSDS'},{codigo:'TRED'},{codigo:'XXXX'}],
 hints:['SELECT * FROM carreras WHERE …']}
```

- `kind`: `q` (consulta, compara filas), `m` (INSERT/UPDATE/DELETE, compara el resultado de `check`), `ddl` (crea vistas, índices o triggers; `act` son sentencias que se ejecutan después para probarlos), `plan` (EXPLAIN QUERY PLAN).
- `cases`: valores de prueba del formulario; usar varios evita que pasen soluciones con valores fijos.
- Los formularios están en el arreglo `FORMS` y el esquema con los datos de ejemplo en `SEED`.

Nota: las soluciones están dentro del código de la página. Sirve para practicar, no para calificar.

## Plan por fases

1. **Fase 1 (navegador):** este laboratorio, niveles 1 a 5 con autocorrección.
2. **Fase 2 (MySQL real):** los mismos formularios en PHP con PDO (`prepare()` y `execute()`) sobre MySQL 8 en XAMPP; procedimientos, funciones y triggers con la sintaxis de MySQL.
3. **Fase 3 (proyecto final):** cada grupo diseña su esquema y sus formularios.

## Materiales de clase (`materiales/`)

- `repaso-sql-mysql/`: scripts `.sql` y presentaciones de la base `universidad` (MySQL 8).
- `infografia-bda/`: infografía de la materia.

## Diferencias con MySQL en el laboratorio

| MySQL | En el laboratorio (SQLite) |
| --- | --- |
| `INT AUTO_INCREMENT` | `INTEGER PRIMARY KEY AUTOINCREMENT` |
| `ENUM(...)` | `TEXT CHECK (col IN (...))` |
| `BOOLEAN` | `INTEGER` 0/1 |
| `START TRANSACTION` | `BEGIN` |
| `SIGNAL SQLSTATE '45000'` | `RAISE(ABORT, '...')` |
| `EXPLAIN` | `EXPLAIN QUERY PLAN` |
