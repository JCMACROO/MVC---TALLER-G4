<?php
// 1. CONECTAR A LA BASE DE DATOS
require_once __DIR__ . "/../config/conect.php";
require_once __DIR__ . "/../controller/method_encrypt.php";

// 2. RECIBIR DATOS DEL FORMULARIO
$nombre = $_POST['nombre'];
$apellido = $_POST['apellido'];
$cedula = $_POST['cedula'];
$fecha_nacimiento = $_POST['fecha_nacimiento'];
$email = $_POST['email'];
$password = $_POST['password'];
$telefono = $_POST['phone'];

// 3. ENCRIPTAR LA CONTRASEÑA (para seguridad)
$password_encriptada = password_hash($password, PASSWORD_DEFAULT);

// 4. VERIFICAR SI EL CORREO YA ESTÁ REGISTRADO
$sql_verificar_email = "SELECT id_usuario FROM usuario WHERE correo = '$email'";
$resultado_email = mysqli_query($conexion, $sql_verificar_email);

// Si encontró resultados, significa que el correo ya existe
if (mysqli_num_rows($resultado_email) > 0) {
    echo "<script>
        alert('Ya existe un usuario registrado con ese correo electrónico.');
        window.history.back();
    </script>";
    exit; // Detener la ejecución
}

// 5. VERIFICAR SI LA CÉDULA YA ESTÁ REGISTRADA
$sql_verificar_cedula = "SELECT id_usuario FROM usuario WHERE cedula = '$cedula'";
$resultado_cedula = mysqli_query($conexion, $sql_verificar_cedula);

if (mysqli_num_rows($resultado_cedula) > 0) {
    echo "<script>
        alert('Ya existe un usuario registrado con esa cédula.');
        window.history.back();
    </script>";
    exit; // Detener la ejecución
}

// 6. INSERTAR USUARIO EN LA BASE DE DATOS (si no existe)
$sql_usuario = "INSERT INTO usuario (nombre, apellido, cedula, fecha_nacimiento, correo, contrasena, numero_telefono) 
                VALUES ('$nombre', '$apellido', '$cedula', '$fecha_nacimiento', '$email', '$password_encriptada', '$telefono')";

// Ejecutar la consulta
if (mysqli_query($conexion, $sql_usuario)) {
    
    // 7. OBTENER EL ID DEL USUARIO QUE ACABAMOS DE CREAR
    $id_usuario_nuevo = mysqli_insert_id($conexion);
    
    // 8. INSERTAR EN LA TABLA CLIENTE (usando el ID del usuario)
    $sql_cliente = "INSERT INTO cliente (id_usuario) VALUES ($id_usuario_nuevo)";
    
    if (mysqli_query($conexion, $sql_cliente)) {
        
        // 9. TODO SALIÓ BIEN - REDIRIGIR AL LOGIN
        $opc_login = encriptar("1");
        echo "<script>
            alert('¡Usuario registrado correctamente! Por favor, inicia sesión.');
            window.location.href='../controller/c_controler.php?opc=" . urlencode($opc_login) . "';
        </script>";
        
    } else {
        // Error al crear el cliente
        echo "<script>
            alert('Error al crear el perfil de cliente');
            window.history.back();
        </script>";
    }
    
} else {
    // Error al crear el usuario
    echo "<script>
        alert('Error inesperado al registrar usuario. Intente nuevamente.');
        window.history.back();
    </script>";
}

// 10. CERRAR CONEXIÓN
mysqli_close($conexion);
?>
