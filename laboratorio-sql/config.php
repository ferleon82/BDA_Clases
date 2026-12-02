<?php
// Conexión al servidor MySQL 8 del laboratorio.
// XAMPP / MySQL local: usuario root sin contraseña (cámbialo si tu instalación tiene otra).
// Servidor compartido: usa un usuario con permisos SOLO sobre las bases que empiezan con DB_PREFIX:
//   CREATE USER 'lab'@'localhost' IDENTIFIED BY 'una-clave';
//   GRANT ALL PRIVILEGES ON `lab\_%`.* TO 'lab'@'localhost';
return [
    'host'     => getenv('LAB_DB_HOST') ?: '127.0.0.1',
    'port'     => (int)(getenv('LAB_DB_PORT') ?: 3306),
    'user'     => getenv('LAB_DB_USER') ?: 'root',
    'password' => getenv('LAB_DB_PASS') !== false ? getenv('LAB_DB_PASS') : '',
    // Cada alumno (sesión del navegador) recibe su propia base: lab_xxxxxxxx.
    // Las correcciones usan bases temporales lab_t_xxxxxxxx que se borran al terminar.
    'prefix'   => 'lab_',
];
