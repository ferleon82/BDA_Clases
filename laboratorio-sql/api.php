<?php
// API del Laboratorio SQL: ejecuta el SQL de los alumnos en MySQL y lo corrige.
// Acciones (POST JSON): init, run, check, console, reset, insecure.
declare(strict_types=1);
header('Content-Type: application/json; charset=utf-8');
session_start();
$CFG = require __DIR__ . '/config.php';
$TAREAS = require __DIR__ . '/tareas.php';
$SEED = file_get_contents(__DIR__ . '/seed.sql');
const INSEGURO = "SELECT nombres, apellidos, sueldo FROM docentes WHERE cedula = '{cedula}' AND email = '{email}'";

function out(array $d, int $code = 200): void { http_response_code($code); echo json_encode($d, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE); exit; }

function conectar(array $c): PDO {
    $pdo = new PDO("mysql:host={$c['host']};port={$c['port']};charset=utf8mb4", $c['user'], $c['password'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_EMULATE_PREPARES => true,          // permite varias sentencias y repetir :parametros
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_NUM,
        PDO::MYSQL_ATTR_MULTI_STATEMENTS => true,
    ]);
    return $pdo;
}

function q(string $n): string { return '`' . str_replace('`', '', $n) . '`'; }

// Crea (o recrea) una base con el esquema y los datos de ejemplo.
function sembrar(PDO $pdo, string $db, string $seed): void {
    $pdo->exec('DROP DATABASE IF EXISTS ' . q($db));
    $pdo->exec('CREATE DATABASE ' . q($db) . ' CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci');
    $pdo->exec('USE ' . q($db));
    $seed = preg_replace('/^\s*--.*$/m', '', $seed);
    foreach (preg_split('/;\s*\n/', $seed) as $st) if (trim($st) !== '') $pdo->exec($st);
}

// Separa el texto en bloques si el alumno usó DELIMITER (como en MySQL Workbench).
function bloques(string $sql): array {
    if (!preg_match('/^\s*DELIMITER\s+/mi', $sql)) return [$sql];
    $out = []; $buf = ''; $del = ';';
    foreach (preg_split('/\R/', $sql) as $line) {
        if (preg_match('/^\s*DELIMITER\s+(\S+)\s*$/i', $line, $m)) {
            if (trim($buf) !== '') $out[] = $buf; $buf = ''; $del = $m[1]; continue;
        }
        $buf .= $line . "\n";
        if ($del !== ';' && str_ends_with(rtrim($line), $del)) {
            $out[] = substr(rtrim($buf), 0, -strlen($del)); $buf = '';
        }
    }
    if (trim($buf) !== '') $out[] = $buf;
    return $out;
}

function valor($v) {
    if ($v === '' || $v === null) return null;
    if (is_int($v) || is_float($v)) return $v;
    if (preg_match('/^-?\d+(\.\d+)?$/', (string)$v) && !preg_match('/^0\d/', (string)$v) && strlen((string)$v) < 9) return $v + 0;
    return (string)$v;
}

// Ejecuta el SQL del alumno con los campos del formulario como parámetros.
// Devuelve el último resultado con columnas, o las filas afectadas; con $todas = true junta todos los resultados.
function ejecutar(PDO $pdo, string $sql, array $vals, bool $todas = false): array {
    $sql = trim($sql);
    if ($sql === '') throw new RuntimeException('El botón está vacío: escribe una sentencia SQL.');
    $last = null; $changed = 0; $sets = [];
    try {
        foreach (bloques($sql) as $b) {
            $b = trim($b); if ($b === '') continue;
            preg_match_all('/(?<![:\w]):([A-Za-z_]\w*)/', preg_replace("/'(?:[^'\\\\]|\\\\.|'')*'/", "''", $b), $m);
            $params = [];
            foreach (array_unique($m[1]) as $k) {
                if (!array_key_exists($k, $vals)) throw new RuntimeException("El parámetro :$k no existe en este formulario.");
                $params[":$k"] = valor($vals[$k]);
            }
            $st = $pdo->prepare($b);
            foreach ($params as $k => $v) $st->bindValue($k, $v, $v === null ? PDO::PARAM_NULL : (is_int($v) ? PDO::PARAM_INT : PDO::PARAM_STR));
            $st->execute();
            do {
                if ($st->columnCount() > 0) {
                    $cols = []; for ($i = 0; $i < $st->columnCount(); $i++) $cols[] = $st->getColumnMeta($i)['name'] ?? "col$i";
                    $r = ['cols' => $cols, 'rows' => $st->fetchAll()];
                    $last = $r; $sets[] = $r;
                } else $changed += max(0, $st->rowCount());
            } while ($st->nextRowset());
            $st->closeCursor();
        }
    } catch (Throwable $e) {
        try { $pdo->exec('ROLLBACK'); } catch (Throwable $_) {}
        throw $e;
    }
    if ($todas) return $sets;
    return $last ? $last + ['changed' => null] : ['cols' => [], 'rows' => [], 'changed' => $changed];
}

function traducir(Throwable $e): string {
    $m = $e->getMessage();
    $code = $e instanceof PDOException && isset($e->errorInfo[1]) ? (int)$e->errorInfo[1] : 0;
    $txt = $e instanceof PDOException && isset($e->errorInfo[2]) ? $e->errorInfo[2] : $m;
    $es = [
        1062 => 'Valor repetido: viola una restricción UNIQUE o PRIMARY KEY.',
        1451 => 'No se puede borrar o cambiar: hay filas hijas que dependen de esta (clave foránea).',
        1452 => 'La fila padre no existe: viola la clave foránea.',
        1048 => 'Una columna NOT NULL recibió NULL.',
        3819 => 'No se cumple una restricción CHECK.',
        1054 => 'Columna desconocida.',
        1146 => 'La tabla o vista no existe.',
        1064 => 'Error de sintaxis.',
        1050 => 'La tabla o vista ya existe.',
        1304 => 'El procedimiento o función ya existe.',
        1359 => 'El trigger ya existe.',
        1061 => 'Ya existe un índice con ese nombre.',
        1418 => 'La función debe declararse DETERMINISTIC, NO SQL o READS SQL DATA.',
        1419 => 'El usuario MySQL del laboratorio no puede crear triggers ni funciones: el administrador debe ejecutar SET GLOBAL log_bin_trust_function_creators = 1 (ver README).',
        1265 => 'Dato truncado: el valor no cabe o no es válido para la columna (por ejemplo, un ENUM).',
        1366 => 'Valor incorrecto para el tipo de la columna.',
        1175 => 'Modo de actualización segura: falta un WHERE con clave.',
        1644 => 'El trigger o procedimiento canceló la operación (SIGNAL).',
    ];
    return $code ? (($es[$code] ?? 'Error de MySQL.') . " [Error $code] " . $txt) : $txt;
}

function normalizar(array $rows, bool $ordered): array {
    $o = array_map(fn($r) => json_encode(array_map(fn($v) => is_numeric($v) ? round((float)$v, 2) : $v, $r), JSON_UNESCAPED_UNICODE), $rows);
    if (!$ordered) sort($o);
    return $o;
}

function probarAct(PDO $pdo, array $t): array {
    $res = [];
    foreach ($t['act'] ?? [] as $a) { try { ejecutar($pdo, $a, []); $res[] = 'OK'; } catch (Throwable $e) { $res[] = 'ERR'; } }
    $rows = [];
    foreach (ejecutar($pdo, $t['check'], [], true) as $s) $rows = array_merge($rows, $s['rows']);
    $rows[] = $res;
    return $rows;
}

// Corre $sql en una base temporal nueva y devuelve lo que hay que comparar.
function resultado(PDO $pdo, array $t, string $sql, array $case, array $CFG, string $SEED): array {
    $tmp = $CFG['prefix'] . 't_' . bin2hex(random_bytes(4));
    sembrar($pdo, $tmp, $SEED);
    try {
        if (!empty($t['setup'])) ejecutar($pdo, $t['setup'], []);
        $r = ejecutar($pdo, $sql, $case);
        if ($t['kind'] === 'q' || $t['kind'] === 'plan') return $r;
        return ['cols' => [], 'rows' => probarAct($pdo, $t)];
    } finally {
        $pdo->exec('DROP DATABASE IF EXISTS ' . q($tmp));
    }
}

function corregir(PDO $pdo, string $id, array $t, string $sql, array $CFG, string $SEED): array {
    if (!empty($t['needs']) && !preg_match($t['needs'], $sql)) {
        $falta = str_starts_with($id, 'x') ? ($id === 'x2' ? 'Falta ROLLBACK.' : 'Debe ser una transacción: START TRANSACTION … COMMIT.') : 'La consigna pide usar ' . ($id === 'f2' ? 'la función fn_estado.' : 'la vista v_notas.');
        return ['ok' => false, 'why' => $falta];
    }
    foreach ($t['cases'] ?? [[]] as $c) {
        try { $a = resultado($pdo, $t, $sql, $c, $CFG, $SEED); }
        catch (Throwable $e) { return ['ok' => false, 'why' => 'Con los datos de prueba ' . json_encode($c, JSON_UNESCAPED_UNICODE) . ' tu SQL falló: ' . traducir($e)]; }
        if ($t['kind'] === 'plan') {
            if (!preg_match('/^\s*EXPLAIN\b/i', $sql)) return ['ok' => false, 'why' => 'Falta EXPLAIN al inicio.'];
            $ki = array_search('key', $a['cols'], true);
            $usa = $ki !== false && in_array($t['index'], array_column($a['rows'], $ki), true);
            return $usa ? ['ok' => true] : ['ok' => false, 'why' => 'El plan no usa el índice ' . $t['index'] . ' (revisa la columna key).'];
        }
        $b = resultado($pdo, $t, $t['sol'], $c, $CFG, $SEED);
        if ($t['kind'] === 'q' && count($a['cols']) !== count($b['cols']))
            return ['ok' => false, 'why' => 'Devuelve ' . count($a['cols']) . ' columnas y se esperaban ' . count($b['cols']) . '. Revisa la consigna.'];
        if (normalizar($a['rows'], !empty($t['ordered'])) !== normalizar($b['rows'], !empty($t['ordered']))) {
            $msg = $t['kind'] !== 'q' ? 'El estado de la base no quedó como se esperaba' : (count($a['rows']) === count($b['rows']) ? 'Las filas no tienen los valores esperados' : 'El resultado no coincide (' . count($a['rows']) . ' filas, se esperaban ' . count($b['rows']) . ')');
            return ['ok' => false, 'why' => $msg . ' con los datos de prueba ' . json_encode($c, JSON_UNESCAPED_UNICODE) . '.' . (!empty($t['ordered']) ? ' El orden también cuenta.' : '')];
        }
    }
    return ['ok' => true];
}

function opciones(PDO $pdo): array {
    return [
        'carreras' => $pdo->query("SELECT id_carrera, CONCAT(codigo, ' · ', nombre) FROM carreras ORDER BY id_carrera")->fetchAll(),
        'cursos'   => $pdo->query("SELECT codigo, CONCAT(codigo, ' · ', nombre) FROM cursos ORDER BY codigo")->fetchAll(),
    ];
}
function esquema(PDO $pdo): array {
    $r = $pdo->query("SELECT TABLE_NAME, GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION SEPARATOR ', ') FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() GROUP BY TABLE_NAME ORDER BY TABLE_NAME")->fetchAll();
    $o = $pdo->query("SELECT CONCAT(ROUTINE_TYPE, ' ', ROUTINE_NAME) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = DATABASE() UNION ALL SELECT CONCAT('TRIGGER ', TRIGGER_NAME) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = DATABASE()")->fetchAll(PDO::FETCH_COLUMN);
    return ['tablas' => $r, 'otros' => $o];
}
function estado(PDO $pdo): array { return ['opts' => opciones($pdo), 'schema' => esquema($pdo)]; }

// ---------------------------------------------------------------------------
try {
    $pdo = conectar($CFG);
} catch (Throwable $e) {
    out(['error' => 'No se pudo conectar a MySQL. Revisa que el servidor esté encendido y los datos de config.php. Detalle: ' . $e->getMessage()], 500);
}
$in = json_decode(file_get_contents('php://input') ?: '{}', true) ?: [];
$action = $in['action'] ?? ($_GET['action'] ?? 'init');
$_SESSION['db'] ??= $CFG['prefix'] . substr(hash('sha256', session_id()), 0, 10);
$db = $_SESSION['db'];

try {
    $existe = $pdo->query("SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = " . $pdo->quote($db))->fetchColumn();
    if (!$existe || $action === 'reset') sembrar($pdo, $db, $SEED);
    $pdo->exec('USE ' . q($db));
} catch (Throwable $e) {
    out(['error' => 'No se pudo preparar la base del alumno: ' . traducir($e)], 500);
}

$tabla = ['carreras' => 'carreras', 'estudiantes' => 'estudiantes', 'matriculas' => 'matriculas', 'seguridad' => 'docentes', 'transacciones' => 'matriculas', 'triggers' => 'auditoria_notas'];

switch ($action) {
    case 'init':
    case 'reset':
        $pub = [];
        foreach ($TAREAS as $id => $t) $pub[] = ['id' => $id] + array_intersect_key($t, array_flip(['form', 'btn', 'lvl', 'kind', 'task', 'hints']));
        out(['tareas' => $pub, 'version' => $pdo->query('SELECT VERSION()')->fetchColumn(), 'db' => $db] + estado($pdo));
    case 'run':
        $t = $TAREAS[$in['task'] ?? ''] ?? null; if (!$t) out(['error' => 'Ejercicio desconocido.'], 400);
        try {
            $r = ejecutar($pdo, (string)($in['sql'] ?? ''), (array)($in['vals'] ?? []));
            $pdo->exec('USE ' . q($db));
            if ($r['changed'] !== null && isset($tabla[$t['form']])) {
                $r['tabla'] = $tabla[$t['form']];
                $r['vista'] = ejecutar($pdo, 'SELECT * FROM ' . $tabla[$t['form']], []);
            }
            out($r + estado($pdo));
        } catch (Throwable $e) { out(['error' => traducir($e)]); }
    case 'check':
        $id = $in['task'] ?? ''; $t = $TAREAS[$id] ?? null; if (!$t) out(['error' => 'Ejercicio desconocido.'], 400);
        try { $r = corregir($pdo, $id, $t, (string)($in['sql'] ?? ''), $CFG, $SEED); }
        catch (Throwable $e) { $r = ['ok' => false, 'why' => traducir($e)]; }
        out($r);
    case 'console':
        try {
            $sets = ejecutar($pdo, (string)($in['sql'] ?? ''), [], true);
            $pdo->exec('USE ' . q($db));
            out(['sets' => $sets] + estado($pdo));
        } catch (Throwable $e) { try { $pdo->exec('USE ' . q($db)); } catch (Throwable $_) {} out(['error' => traducir($e)] + estado($pdo)); }
    case 'insecure':
        $v = (array)($in['vals'] ?? []);
        $sql = str_replace(['{cedula}', '{email}'], [(string)($v['cedula'] ?? ''), (string)($v['email'] ?? '')], INSEGURO);
        try { $r = $pdo->query($sql); $rows = $r->fetchAll(); out(['sql' => $sql, 'cols' => ['nombres', 'apellidos', 'sueldo'], 'rows' => $rows]); }
        catch (Throwable $e) { out(['sql' => $sql, 'error' => traducir($e)]); }
    default:
        out(['error' => 'Acción desconocida.'], 400);
}
