<?php


$conexion = new mysqli("db","root","root","labyer_db");

if ($conexion->connect_errno) {
    die("Error de conexión: " . $conexion->connect_errno);
}

?>