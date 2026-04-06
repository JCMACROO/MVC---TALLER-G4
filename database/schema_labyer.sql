/*-- =====================================================
-- BASE DE DATOS: LABYER (App de Delivery de Licores)
-- RDBMS: MySQL 8.0+
-- Normalización: 3FN/BCNF
-- Fecha: 27 de noviembre de 2025
-- =====================================================

-- Crear base de datos
---CREATE DATABASE labyer_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
*/
USE labyer_db;

-- =====================================================
-- TABLAS DE USUARIOS Y AUTENTICACIÓN
-- =====================================================

-- ============================================
-- PATRÓN DE HERENCIA: SUPERCLASE USUARIO
-- ============================================

-- Tabla: Usuario (SUPERCLASE - Clase Base)
CREATE TABLE usuario (
    id_usuario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    tipo_usuario ENUM('cliente', 'administrador', 'conductor') NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    cedula VARCHAR(20) UNIQUE NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    correo VARCHAR(150) UNIQUE NOT NULL,
    contrasena VARCHAR(255) NOT NULL, -- Hash bcrypt/argon2
    numero_telefono VARCHAR(20),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_ultimo_acceso TIMESTAMP NULL,
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_correo (correo),
    INDEX idx_cedula (cedula),
    INDEX idx_tipo_usuario (tipo_usuario),
    INDEX idx_activo (activo)
) ENGINE=InnoDB;

-- ============================================
-- CLASES DERIVADAS (ESPECIALIZACIONES)
-- ============================================

-- Tabla: Cliente (Datos específicos de clientes)
CREATE TABLE cliente (
    id_cliente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT UNSIGNED UNIQUE NOT NULL,
    fecha_primera_compra TIMESTAMP NULL,
    total_compras DECIMAL(10,2) DEFAULT 0.00,
    cantidad_pedidos INT UNSIGNED DEFAULT 0,
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    INDEX idx_usuario (id_usuario)
) ENGINE=InnoDB;

-- Tabla: Teléfonos del Cliente (Relación 1:N)
CREATE TABLE telefono_cliente (
    id_telefono INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    numero VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    INDEX idx_cliente (id_cliente)
) ENGINE=InnoDB;

-- Tabla: Direcciones del Cliente (Cada cliente registra sus propias direcciones)
CREATE TABLE cliente_direccion (
    id_cliente_direccion INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    direccion_completa VARCHAR(255) NOT NULL,
    referencia VARCHAR(255),
    alias VARCHAR(100), -- Ej: "Casa", "Trabajo", "Casa de mamá"
    predeterminada TINYINT(1) DEFAULT 0,
    activo BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    INDEX idx_cliente (id_cliente)
) ENGINE=InnoDB;

-- Tabla: Administrador (Datos específicos de administradores)
CREATE TABLE administrador (
    id_administrador SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT UNSIGNED UNIQUE NOT NULL,
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    INDEX idx_usuario (id_usuario)
) ENGINE=InnoDB;

-- Tabla: Vehículo
CREATE TABLE vehiculo (
    id_vehiculo SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    placa VARCHAR(20) UNIQUE NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    anio YEAR,
    capacidad_carga DECIMAL(6,2), -- En kg o litros
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_placa (placa)
) ENGINE=InnoDB;

-- Tabla: Conductor (Datos específicos de conductores)
CREATE TABLE conductor (
    id_conductor INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT UNSIGNED UNIQUE NOT NULL,
    id_vehiculo SMALLINT UNSIGNED,
    licencia_conducir VARCHAR(50),
    fecha_vencimiento_licencia DATE,
    calificacion_promedio DECIMAL(3,2) UNSIGNED DEFAULT 5.00,
    cantidad_entregas TINYINT UNSIGNED DEFAULT 0,
    disponible TINYINT(1) DEFAULT 1,
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE,
    FOREIGN KEY (id_vehiculo) REFERENCES vehiculo(id_vehiculo) ON DELETE SET NULL,
    INDEX idx_usuario (id_usuario),
    INDEX idx_vehiculo (id_vehiculo),
    INDEX idx_calificacion (calificacion_promedio),
    INDEX idx_disponible (disponible),
    CHECK (calificacion_promedio BETWEEN 0 AND 5)
) ENGINE=InnoDB;

-- =====================================================
-- TABLAS DE PRODUCTOS Y CATÁLOGO
-- =====================================================

-- Tabla: Categoría
CREATE TABLE categoria (
    id_categoria TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE NOT NULL,
    descripcion VARCHAR(500),
    imagen_url VARCHAR(255),
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_nombre (nombre),
    INDEX idx_activo (activo)
) ENGINE=InnoDB;

-- Tabla: Subcategoría
CREATE TABLE subcategoria (
    id_subcategoria SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_categoria TINYINT UNSIGNED NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(500),
    imagen_url VARCHAR(255),
    activo BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria) ON DELETE CASCADE,
    INDEX idx_categoria (id_categoria),
    INDEX idx_nombre (nombre),
    UNIQUE KEY unique_subcategoria (id_categoria, nombre)
) ENGINE=InnoDB;

-- Tabla: Unidad de Medida (para ventas por unidad, caja, six-pack, java, etc.)
CREATE TABLE unidad_medida (
    id_unidad_medida TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE, -- 'Unidad', 'Caja', 'Six-Pack', 'Java', 'Paquete', 'Docena'
    abreviatura VARCHAR(10) NOT NULL, -- 'Ud', 'Cj', '6-Pack', 'Jv', 'Paq', 'Doc'
    descripcion VARCHAR(200),
    activo BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

-- Tabla: Producto
CREATE TABLE producto (
    id_producto INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion VARCHAR(1000),
    id_subcategoria SMALLINT UNSIGNED NOT NULL,
    id_unidad_medida TINYINT UNSIGNED NOT NULL, -- Referencia a unidad_medida (Unidad, Caja, Java, etc.)
    cantidad_por_unidad TINYINT UNSIGNED NOT NULL DEFAULT 1, -- Ej: 1 para unidades, 12 para javas/cajas, 6 para six-pack
    precio DECIMAL(10,2) UNSIGNED NOT NULL, -- Precio por unidad de medida (precio por caja, por six-pack, etc.)
    stock INT UNSIGNED NOT NULL DEFAULT 0, -- Stock en unidades de medida (ej: 10 cajas, 50 unidades)
    imagen_url VARCHAR(255),
    marca VARCHAR(100),
    contenido VARCHAR(50), -- Ej: "750ml", "1L", "355ml" (contenido individual)
    graduacion_alcoholica DECIMAL(4,2) UNSIGNED, -- Ej: 40.00 para vodka
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_subcategoria) REFERENCES subcategoria(id_subcategoria) ON DELETE RESTRICT,
    FOREIGN KEY (id_unidad_medida) REFERENCES unidad_medida(id_unidad_medida) ON DELETE RESTRICT,
    INDEX idx_subcategoria (id_subcategoria),
    INDEX idx_unidad_medida (id_unidad_medida),
    INDEX idx_nombre (nombre),
    INDEX idx_activo (activo),
    INDEX idx_precio (precio),
    CHECK (precio >= 0),
    CHECK (stock >= 0),
    CHECK (cantidad_por_unidad > 0)
) ENGINE=InnoDB;

-- Tabla: Promociones
CREATE TABLE promocion (
    id_promocion INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion VARCHAR(1000),
    precio DECIMAL(10,2) UNSIGNED NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    imagen_url VARCHAR(255),
    stock_disponible SMALLINT UNSIGNED,
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_fechas (fecha_inicio, fecha_fin),
    INDEX idx_activo (activo),
    CHECK (precio >= 0),
    CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB;

-- Tabla: Detalle de Promoción (Qué productos incluye cada promoción)
CREATE TABLE detalle_promocion_producto (
    id_detalle_promocion INT AUTO_INCREMENT PRIMARY KEY,
    id_promocion INT UNSIGNED NOT NULL,
    id_producto INT UNSIGNED NOT NULL,
    cantidad_incluida INT NOT NULL DEFAULT 1,
    FOREIGN KEY (id_promocion) REFERENCES promocion(id_promocion) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE,
    UNIQUE KEY unique_promocion_producto (id_promocion, id_producto),
    CHECK (cantidad_incluida > 0)
) ENGINE=InnoDB;

-- =====================================================
-- TABLAS DE CARRITO DE COMPRAS
-- =====================================================

-- Tabla: Carrito de Compras
CREATE TABLE carrito_compras (
    id_carrito INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    estado BOOLEAN DEFAULT TRUE, -- true: activo, false: abandonado o convertido en pedido
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    INDEX idx_cliente (id_cliente),
    INDEX idx_estado (estado)
) ENGINE=InnoDB;

-- Tabla: Detalle del Carrito
CREATE TABLE detalle_carrito (
    id_detalle_carrito INT AUTO_INCREMENT PRIMARY KEY,
    id_carrito INT NOT NULL,
    id_producto INT UNSIGNED NULL,
    id_promocion INT UNSIGNED NULL,
    cantidad INT NOT NULL DEFAULT 1,
    fecha_agregado TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_carrito) REFERENCES carrito_compras(id_carrito) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE,
    FOREIGN KEY (id_promocion) REFERENCES promocion(id_promocion) ON DELETE CASCADE,
    CHECK (cantidad > 0),
    CHECK ((id_producto IS NOT NULL AND id_promocion IS NULL) OR 
           (id_producto IS NULL AND id_promocion IS NOT NULL))
) ENGINE=InnoDB;

-- =====================================================
-- TABLAS DE PEDIDOS Y ENTREGAS
-- =====================================================

-- Tabla: Estado de Pedido (Catálogo)
CREATE TABLE estado_pedido (
    id_estado_pedido INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) UNIQUE NOT NULL, -- 'pendiente', 'confirmado', 'en_preparacion', 'en_ruta', 'entregado', 'cancelado'
    descripcion VARCHAR(255),
    orden_flujo TINYINT -- Para seguimiento del flujo
) ENGINE=InnoDB;

-- Insertar estados predefinidos
INSERT INTO estado_pedido (nombre, descripcion, orden_flujo) VALUES
('Pendiente', 'Pedido recibido, esperando confirmación', 1),
('Confirmado', 'Pedido confirmado por el Admin-Conductor', 2),
('En_preparacion', 'Pedido en preparación', 3),
('En_ruta', 'Pedido en camino al destino', 4),
('Entregado', 'Pedido entregado exitosamente', 5),
('Cancelado', 'Pedido cancelado', 6);

-- Tabla: Método de Pago (Catálogo)
CREATE TABLE metodo_pago (
    id_metodo_pago INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) UNIQUE NOT NULL, -- 'efectivo', 'transferencia', 'tarjeta', 'mixto'
    descripcion VARCHAR(255),
    activo BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

-- Insertar métodos de pago
INSERT INTO metodo_pago (nombre, descripcion,activo) VALUES
('efectivo', 'Pago en efectivo al momento de la entrega', TRUE),
('transferencia', 'Transferencia bancaria',TRUE),
('tarjeta', 'Pago con tarjeta de crédito/débito',TRUE),
('mixto', 'Combinación de efectivo y transferencia',TRUE),
('pendiente', 'Pago pendiente - deuda por cobrar',TRUE),
('pago_parcial', 'Pago incompleto - monto pendiente',TRUE);

-- Tabla: Pedidos
CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    id_conductor INT UNSIGNED NULL,
    id_cliente_direccion INT UNSIGNED NOT NULL, -- Referencia a la dirección del cliente
    direccion_entrega_historica VARCHAR(255) NOT NULL, 
    referencia_entrega_historica VARCHAR(255),
    alias_ubicacion_historica VARCHAR(100),
    id_estado_pedido INT NOT NULL DEFAULT 1,
    id_metodo_pago INT NULL,
    fecha_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega_programada DATE,
    hora_entrega_inicio TIME,
    hora_entrega_fin TIME,
    subtotal DECIMAL(10,2) NOT NULL,
    costo_envio DECIMAL(10,2) DEFAULT 0.00,
    descuento DECIMAL(10,2) DEFAULT 0.00,
    total DECIMAL(10,2) NOT NULL,
    observaciones TEXT,
    calificacion_servicio TINYINT UNSIGNED NULL,
    comentario_calificacion VARCHAR(500),
    monto_pagado DECIMAL(10,2) DEFAULT 0.00,
    monto_pendiente DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente) ON DELETE RESTRICT,
    FOREIGN KEY (id_conductor) REFERENCES conductor(id_conductor) ON DELETE SET NULL,
    FOREIGN KEY (id_cliente_direccion) REFERENCES cliente_direccion(id_cliente_direccion) ON DELETE RESTRICT,
    FOREIGN KEY (id_estado_pedido) REFERENCES estado_pedido(id_estado_pedido),
    FOREIGN KEY (id_metodo_pago) REFERENCES metodo_pago(id_metodo_pago),
    INDEX idx_cliente (id_cliente),
    INDEX idx_conductor (id_conductor),
    INDEX idx_cliente_direccion (id_cliente_direccion),
    INDEX idx_estado (id_estado_pedido),
    INDEX idx_fecha_pedido (fecha_pedido),
    INDEX idx_fecha_entrega (fecha_entrega_programada),
    CHECK (calificacion_servicio IS NULL OR (calificacion_servicio BETWEEN 1 AND 5)),
    CHECK (subtotal >= 0),
    CHECK (total >= 0)
) ENGINE=InnoDB;

-- Tabla: Detalle del Pedido
CREATE TABLE detalle_pedido (
    id_detalle_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_producto INT UNSIGNED NULL,
    id_promocion INT UNSIGNED NULL,
    cantidad INT NOT NULL DEFAULT 1,
    precio_unitario DECIMAL(10,2) NOT NULL, -- Precio al momento de la compra
    subtotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE RESTRICT,
    FOREIGN KEY (id_promocion) REFERENCES promocion(id_promocion) ON DELETE RESTRICT,
    INDEX idx_pedido (id_pedido),
    CHECK (cantidad > 0),
    CHECK (precio_unitario >= 0),
    CHECK (subtotal >= 0),
    CHECK ((id_producto IS NOT NULL AND id_promocion IS NULL) OR 
           (id_producto IS NULL AND id_promocion IS NOT NULL))
) ENGINE=InnoDB;

-- Tabla: Historial de Estado del Pedido (Tracking completo)
CREATE TABLE historial_estado_pedido (
    id_historial INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_estado_pedido INT NOT NULL,
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_responsable VARCHAR(100), -- Email del admin/sistema que hizo el cambio
    notas TEXT,
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_estado_pedido) REFERENCES estado_pedido(id_estado_pedido),
    INDEX idx_pedido (id_pedido),
    INDEX idx_fecha (fecha_cambio)
) ENGINE=InnoDB;

-- Tabla: Motivos de Cancelación (Catálogo - como InDriver)
CREATE TABLE motivo_cancelacion (
    id_motivo_cancelacion TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    aplica_para ENUM('cliente', 'administrador', 'conductor') NOT NULL,
    descripcion VARCHAR(150) NOT NULL,
    requiere_detalle_adicional BOOLEAN DEFAULT FALSE,
    activo BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;


-- Tabla: Cancelación de Pedido
CREATE TABLE cancelacion_pedido (
    id_cancelacion INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_motivo_cancelacion TINYINT UNSIGNED NOT NULL,
    detalle_adicional TEXT, -- Para cuando se selecciona "Otro motivo"
    cancelado_por ENUM('cliente', 'administrador', 'sistema') NOT NULL,
    id_usuario_cancela INT, -- ID del cliente o admin que canceló
    fecha_cancelacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reembolso_realizado BOOLEAN DEFAULT FALSE,
    monto_reembolso DECIMAL(10,2),
    FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_motivo_cancelacion) REFERENCES motivo_cancelacion(id_motivo_cancelacion),
    INDEX idx_pedido (id_pedido),
    INDEX idx_fecha (fecha_cancelacion),
    INDEX idx_motivo (id_motivo_cancelacion)
) ENGINE=InnoDB;

--
-- =====================================================
-- ÍNDICES ADICIONALES PARA OPTIMIZACIÓN
-- =====================================================

-- Índices para búsqueda de productos
CREATE FULLTEXT INDEX idx_producto_busqueda ON producto(nombre, descripcion, marca);
CREATE FULLTEXT INDEX idx_promocion_busqueda ON promocion(nombre, descripcion);


-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================

-- Para verificar la estructura creada:
-- SHOW TABLES;
-- SELECT * FROM vista_usuarios_completos;
-- SELECT * FROM vista_clientes_activos;
-- SELECT * FROM vista_conductores_disponibles;
-- SELECT * FROM vista_administradores;
