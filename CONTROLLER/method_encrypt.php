<?php
require_once __DIR__ . "/../config/config.php";

function encriptar($data) {
    // 1. Generar un IV aleatorio y único para esta encriptación
    // Esto calcula el tamaño exacto que necesita el algoritmo (usualmente 16 bytes)
    $iv_length = openssl_cipher_iv_length(COD);
    $iv = openssl_random_pseudo_bytes($iv_length);

    // 2. Encriptar los datos usando la Key y el IV generado
    $cifrado_raw = openssl_encrypt($data, COD, KEY, 0, $iv);

    // 3. Unir el IV + Separador + TextoCifrado
    // El IV es necesario para desencriptar, así que lo mandamos junto al mensaje.
    // Usamos "::" como separador para saber donde termina uno y empieza el otro.
    $texto_final = base64_encode($iv . "::" . $cifrado_raw);

    // 4. Limpieza para URL (opcional pero recomendado)
    // A veces base64 saca '+' que la URL interpreta como espacio.
    // Esto asegura que viaje bien por internet.
    $texto_final = str_replace('+', '-', $texto_final);
    
    return $texto_final;
}

function desencriptar($data) {
    // 1. Revertir la limpieza de URL (si la hiciste arriba)
    $data = str_replace('-', '+', $data);

    // 2. Deshacer el base64
    $data_decoded = base64_decode($data);
    
    // 3. Separar el IV del Mensaje Cifrado
    // Buscamos el separador "::"
    if (strpos($data_decoded, "::") === false) {
        return false; // Si no tiene el separador, es un dato falso o corrupto
    }
    
    // Rompemos la cadena en 2 partes
    list($iv_recibido, $cifrado_recibido) = explode("::", $data_decoded, 2);

    // 4. Validar longitud del IV (seguridad extra)
    $iv_length = openssl_cipher_iv_length(COD);
    if (strlen($iv_recibido) != $iv_length) {
        return false; 
    }

    // 5. Desencriptar usando el IV que venía en el paquete
    return openssl_decrypt($cifrado_recibido, COD, KEY, 0, $iv_recibido);

    
}
?>