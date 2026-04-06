<?php
// 1. CONECTAR A LA BASE DE DATOS Y CARGAR FUNCIONES
require_once __DIR__ . "/../config/conect.php";
require_once __DIR__ . "/../controller/method_encrypt.php";

// 2. RECIBIR DATOS DEL FORMULARIO
$email = $_POST['email'];
$password = $_POST['password'];

// 3. BUSCAR EL USUARIO POR CORREO
$sql_usuario = "SELECT * FROM usuario WHERE correo = '$email'";
$query_users = mysqli_query($conexion, $sql_usuario);

// 4. VERIFICAR SI EXISTE EL USUARIO
if (mysqli_num_rows($query_users) == 1) {
    
    // 5. OBTENER LOS DATOS DEL USUARIO
    $usuario = mysqli_fetch_array($query_users);
    
    // 6. VERIFICAR SI LA CONTRASEÑA ES CORRECTA
    if (password_verify($password, $usuario['contrasena'])) {
        
        // 7. CONTRASEÑA CORRECTA - INICIAR SESIÓN
        session_start();
        $_SESSION['id_usuario'] = $usuario['id_usuario'];
        $_SESSION['nombre'] = $usuario['nombre'];
        $_SESSION['apellido'] = $usuario['apellido'];
        $_SESSION['email'] = $usuario['correo'];
        $_SESSION['tipo_usuario'] = $usuario['tipo_usuario'];
        
        // 8. REDIRIGIR AL INDEX
        echo "<script>
            alert('¡Bienvenido " . $usuario['nombre'] . "!');
            window.location.href = '../index.php';
        </script>";
        
    } else {
        // CONTRASEÑA INCORRECTA
        echo "<script>
            alert('Contraseña incorrecta. Por favor, intenta nuevamente.');
            window.history.back();
        </script>";
    }
    
} else {
    // USUARIO NO ENCONTRADO
    echo "<script>
        alert('No existe una cuenta con ese correo electrónico.');
        window.history.back();
    </script>";
}

// 9. CERRAR CONEXIÓN
mysqli_close($conexion);
?>