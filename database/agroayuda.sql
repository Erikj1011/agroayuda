-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 29-11-2026 a las 06:58:06
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `agroayuda`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel_cache_5c785c036466adea360111aa28563bfd556b5fba', 'i:1;', 1795930148),
('laravel_cache_5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1795930148;', 1795930148);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `calificacion`
--

CREATE TABLE `calificacion` (
  `id_calificacion` int(11) NOT NULL,
  `id_venta_FK` int(11) NOT NULL,
  `puntuacion` tinyint(4) NOT NULL,
  `comentario` varchar(255) DEFAULT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `calificacion`
--

INSERT INTO `calificacion` (`id_calificacion`, `id_venta_FK`, `puntuacion`, `comentario`, `fecha`) VALUES
(1, 1, 5, 'Productos frescos y a tiempo', '2026-11-28 20:51:03');

--
-- Disparadores `calificacion`
--
DELIMITER $$
CREATE TRIGGER `trg_validar_calificacion` BEFORE INSERT ON `calificacion` FOR EACH ROW BEGIN
  DECLARE v_estado VARCHAR(30);
  SELECT p.estado INTO v_estado
  FROM venta v JOIN pedido p ON p.id_pedido = v.id_pedido_FK
  WHERE v.id_venta = NEW.id_venta_FK;
  IF v_estado IS NULL OR v_estado <> 'Entregado' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: solo se califican pedidos entregados.';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `carrito`
--

CREATE TABLE `carrito` (
  `id_carrito` int(11) NOT NULL,
  `id_comprador_FK` int(11) NOT NULL,
  `estado` enum('Abierto','Convertido','Abandonado') NOT NULL DEFAULT 'Abierto',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `carrito`
--

INSERT INTO `carrito` (`id_carrito`, `id_comprador_FK`, `estado`, `fecha_creacion`) VALUES
(1, 4, 'Convertido', '2026-11-28 20:51:03');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categoria`
--

CREATE TABLE `categoria` (
  `id_categoria` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `descripcion` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `categoria`
--

INSERT INTO `categoria` (`id_categoria`, `nombre`, `descripcion`) VALUES
(1, 'Frutas', 'Frutas frescas'),
(2, 'Verduras', 'Hortalizas y verduras'),
(3, 'Tuberculos', 'Papa, yuca y similares'),
(4, 'Granos', 'Frijol, maiz, arveja');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_carrito`
--

CREATE TABLE `detalle_carrito` (
  `id_detalle_carrito` int(11) NOT NULL,
  `id_carrito_FK` int(11) NOT NULL,
  `id_producto_FK` int(11) NOT NULL,
  `cantidad` decimal(10,2) NOT NULL
) ;

--
-- Volcado de datos para la tabla `detalle_carrito`
--

INSERT INTO `detalle_carrito` (`id_detalle_carrito`, `id_carrito_FK`, `id_producto_FK`, `cantidad`) VALUES
(1, 1, 1, 5.00),
(2, 1, 2, 3.00);

--
-- Disparadores `detalle_carrito`
--
DELIMITER $$
CREATE TRIGGER `trg_validar_stock_carrito` BEFORE INSERT ON `detalle_carrito` FOR EACH ROW BEGIN
  DECLARE v_stock DECIMAL(10,2) DEFAULT NULL;
  DECLARE v_estado VARCHAR(20);
  SELECT stock, estado INTO v_stock, v_estado
  FROM producto WHERE id_producto = NEW.id_producto_FK;
  IF v_stock IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el producto no existe.';
  ELSEIF v_estado <> 'Activo' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Producto agotado o no disponible.';
  ELSEIF NEW.cantidad > v_stock THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No hay suficiente stock para esa cantidad.';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_pedido`
--

CREATE TABLE `detalle_pedido` (
  `id_detalle_pedido` int(11) NOT NULL,
  `id_pedido_FK` int(11) NOT NULL,
  `id_producto_FK` int(11) NOT NULL,
  `cantidad` decimal(10,2) NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL DEFAULT 0.00,
  `descuento_pct` decimal(5,2) NOT NULL DEFAULT 0.00,
  `subtotal` decimal(12,2) NOT NULL DEFAULT 0.00
) ;

--
-- Volcado de datos para la tabla `detalle_pedido`
--

INSERT INTO `detalle_pedido` (`id_detalle_pedido`, `id_pedido_FK`, `id_producto_FK`, `cantidad`, `precio_unitario`, `descuento_pct`, `subtotal`) VALUES
(1, 1, 1, 5.00, 5000.00, 10.00, 22500.00),
(2, 1, 2, 3.00, 3500.00, 0.00, 10500.00),
(3, 2, 4, 2.00, 95000.00, 0.00, 190000.00),
(4, 2, 6, 8.00, 6000.00, 0.00, 48000.00),
(5, 3, 5, 10.00, 2500.00, 0.00, 25000.00);

--
-- Disparadores `detalle_pedido`
--
DELIMITER $$
CREATE TRIGGER `trg_reservar_stock_detalle_pedido` AFTER INSERT ON `detalle_pedido` FOR EACH ROW BEGIN
  DECLARE v_antes DECIMAL(10,2);
  SELECT stock INTO v_antes FROM producto WHERE id_producto = NEW.id_producto_FK;

  UPDATE producto
  SET estado = IF(stock - NEW.cantidad = 0, 'Agotado', estado),
      stock  = stock - NEW.cantidad
  WHERE id_producto = NEW.id_producto_FK AND stock >= NEW.cantidad;

  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el stock cambio, intente de nuevo.';
  END IF;

  INSERT INTO movimiento_stock
    (id_producto_FK, id_pedido_FK, tipo, cantidad, stock_anterior, stock_nuevo, motivo)
  VALUES (NEW.id_producto_FK, NEW.id_pedido_FK, 'RESERVA', NEW.cantidad,
          v_antes, v_antes - NEW.cantidad, CONCAT('Reserva pedido ', NEW.id_pedido_FK));

  UPDATE pedido SET total = total + NEW.subtotal WHERE id_pedido = NEW.id_pedido_FK;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_validar_stock_detalle_pedido` BEFORE INSERT ON `detalle_pedido` FOR EACH ROW BEGIN
  DECLARE v_stock DECIMAL(10,2) DEFAULT NULL;
  DECLARE v_precio DECIMAL(10,2);
  DECLARE v_estado VARCHAR(20);
  DECLARE v_productor INT;
  DECLARE v_productor_pedido INT;
  DECLARE v_estado_pedido VARCHAR(30);
  DECLARE v_desc DECIMAL(5,2) DEFAULT 0;

  SELECT stock, precio, estado, id_productor_FK
    INTO v_stock, v_precio, v_estado, v_productor
  FROM producto WHERE id_producto = NEW.id_producto_FK
  FOR UPDATE;

  SELECT id_productor_FK, estado INTO v_productor_pedido, v_estado_pedido
  FROM pedido WHERE id_pedido = NEW.id_pedido_FK;

  IF v_stock IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el producto no existe.';
  ELSEIF v_estado_pedido <> 'Pendiente de pago' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el pedido ya no admite productos.';
  ELSEIF v_productor <> v_productor_pedido THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el producto es de otro productor.';
  ELSEIF v_estado <> 'Activo' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el producto no esta disponible.';
  ELSEIF NEW.cantidad > v_stock THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: no hay suficiente stock para este producto.';
  END IF;

  SELECT IFNULL(MAX(porcentaje),0) INTO v_desc
  FROM promocion
  WHERE id_producto_FK = NEW.id_producto_FK AND estado = 'Activa'
    AND CURDATE() BETWEEN fecha_inicio AND fecha_fin;

  SET NEW.precio_unitario = v_precio;
  SET NEW.descuento_pct   = v_desc;
  SET NEW.subtotal        = ROUND(v_precio * NEW.cantidad * (1 - v_desc/100), 2);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `gps_seguimiento`
--

CREATE TABLE `gps_seguimiento` (
  `id_gps` int(11) NOT NULL,
  `id_transporte_FK` int(11) NOT NULL,
  `latitud` decimal(10,7) NOT NULL,
  `longitud` decimal(10,7) NOT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `gps_seguimiento`
--

INSERT INTO `gps_seguimiento` (`id_gps`, `id_transporte_FK`, `latitud`, `longitud`, `fecha_registro`) VALUES
(1, 1, 4.3367000, -74.3638000, '2026-11-28 20:51:03'),
(2, 1, 4.5000000, -74.2500000, '2026-11-28 20:51:03'),
(3, 1, 4.6280000, -74.0650000, '2026-11-28 20:51:03');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historial_estado_pedido`
--

CREATE TABLE `historial_estado_pedido` (
  `id_historial` int(11) NOT NULL,
  `id_pedido_FK` int(11) NOT NULL,
  `estado_anterior` varchar(30) DEFAULT NULL,
  `estado_nuevo` varchar(30) NOT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `historial_estado_pedido`
--

INSERT INTO `historial_estado_pedido` (`id_historial`, `id_pedido_FK`, `estado_anterior`, `estado_nuevo`, `fecha`) VALUES
(1, 1, 'Pendiente de pago', 'Pagado', '2026-11-28 20:51:03'),
(2, 1, 'Pagado', 'En camino', '2026-11-28 20:51:03'),
(3, 1, 'En camino', 'Entregado', '2026-11-28 20:51:03'),
(4, 3, 'Pendiente de pago', 'Cancelado', '2026-11-28 20:51:03');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimiento_stock`
--

CREATE TABLE `movimiento_stock` (
  `id_movimiento` int(11) NOT NULL,
  `id_producto_FK` int(11) NOT NULL,
  `id_pedido_FK` int(11) DEFAULT NULL,
  `tipo` enum('ENTRADA','RESERVA','RESTITUCION','AJUSTE') NOT NULL,
  `cantidad` decimal(10,2) NOT NULL,
  `stock_anterior` decimal(10,2) NOT NULL,
  `stock_nuevo` decimal(10,2) NOT NULL,
  `motivo` varchar(255) DEFAULT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `movimiento_stock`
--

INSERT INTO `movimiento_stock` (`id_movimiento`, `id_producto_FK`, `id_pedido_FK`, `tipo`, `cantidad`, `stock_anterior`, `stock_nuevo`, `motivo`, `fecha`) VALUES
(1, 1, NULL, 'ENTRADA', 100.00, 0.00, 100.00, 'Inventario inicial', '2026-11-28 20:51:03'),
(2, 2, NULL, 'ENTRADA', 40.00, 0.00, 40.00, 'Inventario inicial', '2026-11-28 20:51:03'),
(3, 3, NULL, 'ENTRADA', 30.00, 0.00, 30.00, 'Inventario inicial', '2026-11-28 20:51:03'),
(4, 4, NULL, 'ENTRADA', 12.00, 0.00, 12.00, 'Inventario inicial', '2026-11-28 20:51:03'),
(5, 5, NULL, 'ENTRADA', 50.00, 0.00, 50.00, 'Inventario inicial', '2026-11-28 20:51:03'),
(6, 6, NULL, 'ENTRADA', 8.00, 0.00, 8.00, 'Inventario inicial', '2026-11-28 20:51:03'),
(8, 1, 1, 'RESERVA', 5.00, 100.00, 95.00, 'Reserva pedido 1', '2026-11-28 20:51:03'),
(9, 2, 1, 'RESERVA', 3.00, 40.00, 37.00, 'Reserva pedido 1', '2026-11-28 20:51:03'),
(10, 4, 2, 'RESERVA', 2.00, 12.00, 10.00, 'Reserva pedido 2', '2026-11-28 20:51:03'),
(11, 6, 2, 'RESERVA', 8.00, 8.00, 0.00, 'Reserva pedido 2', '2026-11-28 20:51:03'),
(12, 5, 3, 'RESERVA', 10.00, 50.00, 40.00, 'Reserva pedido 3', '2026-11-28 20:51:03'),
(13, 5, 3, 'RESTITUCION', 10.00, 40.00, 50.00, 'Cancelacion pedido 3', '2026-11-28 20:51:03');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pago`
--

CREATE TABLE `pago` (
  `id_pago` int(11) NOT NULL,
  `id_pedido_FK` int(11) NOT NULL,
  `metodo` enum('PSE','Tarjeta','Nequi','Daviplata','Efectivo') NOT NULL,
  `referencia_externa` varchar(60) DEFAULT NULL,
  `monto` decimal(12,2) NOT NULL,
  `estado` enum('Pendiente','Aprobado','Rechazado','Reembolsado') NOT NULL DEFAULT 'Pendiente',
  `fecha_pago` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `pago`
--

INSERT INTO `pago` (`id_pago`, `id_pedido_FK`, `metodo`, `referencia_externa`, `monto`, `estado`, `fecha_pago`) VALUES
(1, 1, 'PSE', 'PSE-0001', 33000.00, 'Aprobado', '2026-11-28 20:51:03');

--
-- Disparadores `pago`
--
DELIMITER $$
CREATE TRIGGER `trg_generar_venta_insert` AFTER INSERT ON `pago` FOR EACH ROW BEGIN
  IF NEW.estado = 'Aprobado' THEN
    INSERT INTO venta (id_pedido_FK, id_pago_FK, numero_comprobante, total)
    VALUES (NEW.id_pedido_FK, NEW.id_pago, CONCAT('CP-', LPAD(NEW.id_pago, 6, '0')), NEW.monto);
    UPDATE pedido SET estado = 'Pagado' WHERE id_pedido = NEW.id_pedido_FK;
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_generar_venta_update` AFTER UPDATE ON `pago` FOR EACH ROW BEGIN
  IF NEW.estado = 'Aprobado' AND OLD.estado <> 'Aprobado' THEN
    INSERT INTO venta (id_pedido_FK, id_pago_FK, numero_comprobante, total)
    VALUES (NEW.id_pedido_FK, NEW.id_pago, CONCAT('CP-', LPAD(NEW.id_pago, 6, '0')), NEW.monto);
    UPDATE pedido SET estado = 'Pagado' WHERE id_pedido = NEW.id_pedido_FK;
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_validar_pago` BEFORE INSERT ON `pago` FOR EACH ROW BEGIN
  DECLARE v_total DECIMAL(12,2);
  DECLARE v_estado VARCHAR(30);
  SELECT total, estado INTO v_total, v_estado FROM pedido WHERE id_pedido = NEW.id_pedido_FK;
  IF v_estado <> 'Pendiente de pago' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el pedido no esta pendiente de pago.';
  ELSEIF NEW.monto <> v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el monto no coincide con el total del pedido.';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedido`
--

CREATE TABLE `pedido` (
  `id_pedido` int(11) NOT NULL,
  `id_comprador_FK` int(11) NOT NULL,
  `id_productor_FK` int(11) NOT NULL,
  `id_carrito_FK` int(11) DEFAULT NULL,
  `direccion_entrega` varchar(150) NOT NULL,
  `ciudad_entrega` varchar(60) NOT NULL,
  `total` decimal(12,2) NOT NULL DEFAULT 0.00,
  `estado` enum('Pendiente de pago','Pagado','En preparacion','En camino','Entregado','Cancelado') NOT NULL DEFAULT 'Pendiente de pago',
  `fecha_pedido` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_vence_reserva` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pedido`
--

INSERT INTO `pedido` (`id_pedido`, `id_comprador_FK`, `id_productor_FK`, `id_carrito_FK`, `direccion_entrega`, `ciudad_entrega`, `total`, `estado`, `fecha_pedido`, `fecha_vence_reserva`) VALUES
(1, 4, 2, 1, 'Calle 45 # 20-15', 'Bogota', 33000.00, 'Entregado', '2026-11-28 20:51:03', '2026-11-28 21:21:03'),
(2, 5, 3, NULL, 'Av 68 # 30-40', 'Bogota', 238000.00, 'Pendiente de pago', '2026-11-28 20:51:03', '2026-11-28 21:21:03'),
(3, 4, 3, NULL, 'Calle 45 # 20-15', 'Bogota', 25000.00, 'Cancelado', '2026-11-28 20:51:03', NULL);

--
-- Disparadores `pedido`
--
DELIMITER $$
CREATE TRIGGER `trg_cambio_estado_pedido` AFTER UPDATE ON `pedido` FOR EACH ROW BEGIN
  IF NEW.estado <> OLD.estado THEN
    INSERT INTO historial_estado_pedido (id_pedido_FK, estado_anterior, estado_nuevo)
    VALUES (NEW.id_pedido, OLD.estado, NEW.estado);
  END IF;

  IF NEW.estado = 'Cancelado' AND OLD.estado <> 'Cancelado' THEN
    INSERT INTO movimiento_stock
      (id_producto_FK, id_pedido_FK, tipo, cantidad, stock_anterior, stock_nuevo, motivo)
    SELECT p.id_producto, NEW.id_pedido, 'RESTITUCION', d.cantidad,
           p.stock, p.stock + d.cantidad, CONCAT('Cancelacion pedido ', NEW.id_pedido)
    FROM detalle_pedido d JOIN producto p ON p.id_producto = d.id_producto_FK
    WHERE d.id_pedido_FK = NEW.id_pedido;

    UPDATE producto p
    JOIN detalle_pedido d ON d.id_producto_FK = p.id_producto
    SET p.estado = IF(p.estado = 'Agotado', 'Activo', p.estado),
        p.stock  = p.stock + d.cantidad
    WHERE d.id_pedido_FK = NEW.id_pedido;
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `producto`
--

CREATE TABLE `producto` (
  `id_producto` int(11) NOT NULL,
  `id_productor_FK` int(11) NOT NULL,
  `id_categoria_FK` int(11) NOT NULL,
  `nombre` varchar(80) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `unidad_medida` enum('Kilogramo','Libra','Bulto','Caja','Unidad') NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  `stock` decimal(10,2) NOT NULL DEFAULT 0.00,
  `stock_minimo` decimal(10,2) NOT NULL DEFAULT 0.00,
  `fecha_cosecha` date DEFAULT NULL,
  `imagen_url` varchar(255) DEFAULT NULL,
  `estado` enum('Activo','Agotado','Inactivo') NOT NULL DEFAULT 'Activo',
  `fecha_publicacion` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `producto`
--

INSERT INTO `producto` (`id_producto`, `id_productor_FK`, `id_categoria_FK`, `nombre`, `descripcion`, `unidad_medida`, `precio`, `stock`, `stock_minimo`, `fecha_cosecha`, `imagen_url`, `estado`, `fecha_publicacion`) VALUES
(1, 2, 1, 'Mango', 'Mango tommy', 'Kilogramo', 5000.00, 95.00, 10.00, '2026-11-20', NULL, 'Activo', '2026-11-28 20:51:03'),
(2, 2, 2, 'Tomate', 'Tomate chonto', 'Kilogramo', 3500.00, 37.00, 5.00, '2026-11-22', NULL, 'Activo', '2026-11-28 20:51:03'),
(3, 2, 1, 'Aguacate', 'Aguacate hass', 'Kilogramo', 8000.00, 30.00, 5.00, '2026-11-21', NULL, 'Activo', '2026-11-28 20:51:03'),
(4, 3, 3, 'Papa', 'Papa pastusa', 'Bulto', 95000.00, 10.00, 2.00, '2026-11-18', NULL, 'Activo', '2026-11-28 20:51:03'),
(5, 3, 2, 'Zanahoria', 'Zanahoria fresca', 'Kilogramo', 2500.00, 50.00, 5.00, '2026-11-23', NULL, 'Activo', '2026-11-28 20:51:03'),
(6, 3, 4, 'Frijol', 'Frijol cargamanto', 'Libra', 6000.00, 0.00, 3.00, '2026-11-10', NULL, 'Agotado', '2026-11-28 20:51:03');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `promocion`
--

CREATE TABLE `promocion` (
  `id_promocion` int(11) NOT NULL,
  `id_producto_FK` int(11) NOT NULL,
  `porcentaje` decimal(5,2) NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` enum('Activa','Inactiva') NOT NULL DEFAULT 'Activa'
) ;

--
-- Volcado de datos para la tabla `promocion`
--

INSERT INTO `promocion` (`id_promocion`, `id_producto_FK`, `porcentaje`, `fecha_inicio`, `fecha_fin`, `estado`) VALUES
(1, 1, 10.00, '2026-11-01', '2026-12-31', 'Activa');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rol`
--

CREATE TABLE `rol` (
  `id_rol` int(11) NOT NULL,
  `nombre` varchar(30) NOT NULL,
  `descripcion` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rol`
--

INSERT INTO `rol` (`id_rol`, `nombre`, `descripcion`) VALUES
(1, 'Administrador', 'Gestiona usuarios, categorias e informes'),
(2, 'Productor', 'Publica productos y prepara pedidos'),
(3, 'Comprador', 'Compra productos'),
(4, 'Conductor', 'Realiza entregas');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('5RZfE159SG2kJ3SveRfRiMLglpQzPxJxS75xS2gc', 2, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Code/1.148.0 Chrome/150.0.7871.250 Electron/43.8.10 Safari/537.36', 'YTo1OntzOjY6Il90b2tlbiI7czo0MDoid1l0dnJTdTNndGVZS2pkZXV3aFh5bHRMNWlxVmxPTDluVEpZMEtKSCI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6Mjc6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMC9sb2dpbiI7czo1OiJyb3V0ZSI7czo1OiJsb2dpbiI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fXM6NTA6ImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjtpOjI7czoxNzoicGFzc3dvcmRfaGFzaF93ZWIiO3M6NjQ6ImMwMTQ0MDkyNzcyMjdjYWM3NWZkNDUxZjk4NmJjYTlkOTVmMmM3ZjAwZGJjNmI5OTE2YzM4MDhiZjAyOWVlMzciO30=', 1795922311),
('8AWngkZMuVnNwAnpywnQoP3IhvCDV7oE75xbJg6Z', 2, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'YTo1OntzOjY6Il90b2tlbiI7czo0MDoicU9jM2tCWE5UTzZhUVBFMnY4SjhUUFY5SGpYa3BQVHNXSHJwZUZ0eiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6Mjc6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMC9sb2dpbiI7czo1OiJyb3V0ZSI7czo1OiJsb2dpbiI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fXM6NTA6ImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjtpOjI7czoxNzoicGFzc3dvcmRfaGFzaF93ZWIiO3M6NjQ6ImMwMTQ0MDkyNzcyMjdjYWM3NWZkNDUxZjk4NmJjYTlkOTVmMmM3ZjAwZGJjNmI5OTE2YzM4MDhiZjAyOWVlMzciO30=', 1795922429),
('QC0Hpi0gjLbqjEYkJiWCGdb8muEWvVZ3Q4BnffaF', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Code/1.148.0 Chrome/150.0.7871.250 Electron/43.8.10 Safari/537.36', 'YToyOntzOjY6Il90b2tlbiI7czo0MDoicEQxQlF0ZFJNbGdBbDR4MTV5NE1TYURlQmlKYWVOUkhpWU9ydmxpYiI7czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1795922312);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `transporte`
--

CREATE TABLE `transporte` (
  `id_transporte` int(11) NOT NULL,
  `id_venta_FK` int(11) NOT NULL,
  `id_vehiculo_FK` int(11) NOT NULL,
  `direccion_origen` varchar(150) NOT NULL,
  `direccion_destino` varchar(150) NOT NULL,
  `costo_envio` decimal(10,2) NOT NULL DEFAULT 0.00,
  `estado` enum('Asignado','Recogido','En ruta','Entregado','Fallido') NOT NULL DEFAULT 'Asignado',
  `codigo_entrega` varchar(6) DEFAULT NULL,
  `fecha_asignacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_entrega` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `transporte`
--

INSERT INTO `transporte` (`id_transporte`, `id_venta_FK`, `id_vehiculo_FK`, `direccion_origen`, `direccion_destino`, `costo_envio`, `estado`, `codigo_entrega`, `fecha_asignacion`, `fecha_entrega`) VALUES
(1, 1, 1, 'Vereda El Rosal, Fusagasuga', 'Calle 45 # 20-15, Bogota', 15000.00, 'Entregado', '482913', '2026-11-28 20:51:03', '2026-11-28 20:51:03');

--
-- Disparadores `transporte`
--
DELIMITER $$
CREATE TRIGGER `trg_ocupar_vehiculo` AFTER INSERT ON `transporte` FOR EACH ROW BEGIN
  UPDATE vehiculo SET estado = 'Ocupado' WHERE id_vehiculo = NEW.id_vehiculo_FK;
  UPDATE pedido p JOIN venta v ON v.id_pedido_FK = p.id_pedido
  SET p.estado = 'En camino' WHERE v.id_venta = NEW.id_venta_FK;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_transporte_entregado` BEFORE UPDATE ON `transporte` FOR EACH ROW BEGIN
  IF NEW.estado = 'Entregado' AND OLD.estado <> 'Entregado' THEN
    SET NEW.fecha_entrega = NOW();
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_transporte_entregado_after` AFTER UPDATE ON `transporte` FOR EACH ROW BEGIN
  IF NEW.estado = 'Entregado' AND OLD.estado <> 'Entregado' THEN
    UPDATE pedido p JOIN venta v ON v.id_pedido_FK = p.id_pedido
    SET p.estado = 'Entregado' WHERE v.id_venta = NEW.id_venta_FK;
    UPDATE vehiculo SET estado = 'Disponible' WHERE id_vehiculo = NEW.id_vehiculo_FK;
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_validar_vehiculo` BEFORE INSERT ON `transporte` FOR EACH ROW BEGIN
  DECLARE v_estado VARCHAR(20);
  SELECT estado INTO v_estado FROM vehiculo WHERE id_vehiculo = NEW.id_vehiculo_FK FOR UPDATE;
  IF v_estado <> 'Disponible' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: el vehiculo no esta disponible.';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario`
--

CREATE TABLE `usuario` (
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(60) NOT NULL,
  `apellido` varchar(60) NOT NULL,
  `documento` varchar(20) NOT NULL,
  `correo` varchar(100) NOT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `direccion` varchar(150) DEFAULT NULL,
  `ciudad` varchar(60) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `estado` enum('Activo','Inactivo','Bloqueado') NOT NULL DEFAULT 'Activo',
  `fecha_registro` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuario`
--

INSERT INTO `usuario` (`id_usuario`, `nombre`, `apellido`, `documento`, `correo`, `telefono`, `direccion`, `ciudad`, `password_hash`, `estado`, `fecha_registro`) VALUES
(1, 'Laura', 'Gomez', '1000000001', 'admin@agroayuda.com', '3000000001', 'Cra 7 # 10-20', 'Bogota', '$2y$12$WCK3KIjG3LqjawD89RQW5OhFJcAcCMr9yr/PrNIKMjHFp9bqIqG06', 'Activo', '2026-11-28 20:51:03'),
(2, 'Carlos', 'Rodriguez', '1000000002', 'carlos@agroayuda.com', '3000000002', 'Vereda El Rosal', 'Fusagasuga', '$2y$12$WCK3KIjG3LqjawD89RQW5OhFJcAcCMr9yr/PrNIKMjHFp9bqIqG06', 'Activo', '2026-11-28 20:51:03'),
(3, 'Maria', 'Lopez', '1000000003', 'maria@agroayuda.com', '3000000003', 'Finca La Esperanza', 'Silvania', '$2y$12$WCK3KIjG3LqjawD89RQW5OhFJcAcCMr9yr/PrNIKMjHFp9bqIqG06', 'Activo', '2026-11-28 20:51:03'),
(4, 'Andres', 'Perez', '1000000004', 'andres@agroayuda.com', '3000000004', 'Calle 45 # 20-15', 'Bogota', '$2y$12$WCK3KIjG3LqjawD89RQW5OhFJcAcCMr9yr/PrNIKMjHFp9bqIqG06', 'Activo', '2026-11-28 20:51:03'),
(5, 'Sofia', 'Martinez', '1000000005', 'sofia@agroayuda.com', '3000000005', 'Av 68 # 30-40', 'Bogota', '$2y$12$WCK3KIjG3LqjawD89RQW5OhFJcAcCMr9yr/PrNIKMjHFp9bqIqG06', 'Activo', '2026-11-28 20:51:03'),
(6, 'Jorge', 'Ramirez', '1000000006', 'jorge@agroayuda.com', '3000000006', 'Calle 13 # 50-10', 'Bogota', '$2y$12$WCK3KIjG3LqjawD89RQW5OhFJcAcCMr9yr/PrNIKMjHFp9bqIqG06', 'Activo', '2026-11-28 20:51:03'),
(9, 'Erik', 'Sierra', '1141322302', 'erik_sierra10@hotmail.com', NULL, NULL, NULL, '$2y$12$87jJ.e8aVP23Kb63FpyTO.4sLz50MT45r8tNTD6SAB5S2mghz.o2i', 'Activo', '2026-11-29 00:13:50'),
(10, 'Diego', 'Sierra', '1000160358', 'diegoaljandr@gmail.com', NULL, NULL, NULL, '$2y$12$hn.VldtWrU9IP0RhRAbjA.hUB9mpikPal5iGv5WBEd4uTPD8H0frW', 'Activo', '2026-11-29 00:27:17');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_rol`
--

CREATE TABLE `usuario_rol` (
  `id_usuario_FK` int(11) NOT NULL,
  `id_rol_FK` int(11) NOT NULL,
  `fecha_asignacion` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuario_rol`
--

INSERT INTO `usuario_rol` (`id_usuario_FK`, `id_rol_FK`, `fecha_asignacion`) VALUES
(1, 1, '2026-11-28 20:51:03'),
(2, 2, '2026-11-28 20:51:03'),
(3, 2, '2026-11-28 20:51:03'),
(3, 3, '2026-11-28 20:51:03'),
(4, 3, '2026-11-28 20:51:03'),
(5, 3, '2026-11-28 20:51:03'),
(6, 4, '2026-11-28 20:51:03'),
(9, 3, '2026-11-29 00:13:50'),
(10, 3, '2026-11-29 00:27:18');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vehiculo`
--

CREATE TABLE `vehiculo` (
  `id_vehiculo` int(11) NOT NULL,
  `id_conductor_FK` int(11) NOT NULL,
  `placa` varchar(10) NOT NULL,
  `tipo` enum('Moto','Carro','Camioneta','Camion') NOT NULL,
  `capacidad_kg` decimal(10,2) NOT NULL,
  `estado` enum('Disponible','Ocupado','Mantenimiento') NOT NULL DEFAULT 'Disponible'
) ;

--
-- Volcado de datos para la tabla `vehiculo`
--

INSERT INTO `vehiculo` (`id_vehiculo`, `id_conductor_FK`, `placa`, `tipo`, `capacidad_kg`, `estado`) VALUES
(1, 6, 'ABC123', 'Camioneta', 1500.00, 'Disponible'),
(2, 6, 'XYZ789', 'Moto', 80.00, 'Disponible');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `venta`
--

CREATE TABLE `venta` (
  `id_venta` int(11) NOT NULL,
  `id_pedido_FK` int(11) NOT NULL,
  `id_pago_FK` int(11) NOT NULL,
  `numero_comprobante` varchar(20) NOT NULL,
  `total` decimal(12,2) NOT NULL,
  `fecha_venta` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `venta`
--

INSERT INTO `venta` (`id_venta`, `id_pedido_FK`, `id_pago_FK`, `numero_comprobante`, `total`, `fecha_venta`) VALUES
(1, 1, 1, 'CP-000001', 33000.00, '2026-11-28 20:51:03');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_alerta_stock`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vw_alerta_stock` (
`id_producto` int(11)
,`nombre` varchar(80)
,`stock` decimal(10,2)
,`stock_minimo` decimal(10,2)
,`estado` enum('Activo','Agotado','Inactivo')
,`productor` varchar(121)
);

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_alerta_stock`
--
DROP TABLE IF EXISTS `vw_alerta_stock`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_alerta_stock`  AS SELECT `p`.`id_producto` AS `id_producto`, `p`.`nombre` AS `nombre`, `p`.`stock` AS `stock`, `p`.`stock_minimo` AS `stock_minimo`, `p`.`estado` AS `estado`, concat(`u`.`nombre`,' ',`u`.`apellido`) AS `productor` FROM (`producto` `p` join `usuario` `u` on(`u`.`id_usuario` = `p`.`id_productor_FK`)) WHERE `p`.`stock` <= `p`.`stock_minimo` ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indices de la tabla `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indices de la tabla `calificacion`
--
ALTER TABLE `calificacion`
  ADD PRIMARY KEY (`id_calificacion`),
  ADD UNIQUE KEY `id_venta_FK` (`id_venta_FK`);

--
-- Indices de la tabla `carrito`
--
ALTER TABLE `carrito`
  ADD PRIMARY KEY (`id_carrito`),
  ADD KEY `fk_carrito_comprador` (`id_comprador_FK`);

--
-- Indices de la tabla `categoria`
--
ALTER TABLE `categoria`
  ADD PRIMARY KEY (`id_categoria`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `detalle_carrito`
--
ALTER TABLE `detalle_carrito`
  ADD PRIMARY KEY (`id_detalle_carrito`),
  ADD UNIQUE KEY `uq_carrito_producto` (`id_carrito_FK`,`id_producto_FK`),
  ADD KEY `fk_dc_producto` (`id_producto_FK`);

--
-- Indices de la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  ADD PRIMARY KEY (`id_detalle_pedido`),
  ADD UNIQUE KEY `uq_pedido_producto` (`id_pedido_FK`,`id_producto_FK`),
  ADD KEY `fk_dp_producto` (`id_producto_FK`);

--
-- Indices de la tabla `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indices de la tabla `gps_seguimiento`
--
ALTER TABLE `gps_seguimiento`
  ADD PRIMARY KEY (`id_gps`),
  ADD KEY `idx_gps_fecha` (`id_transporte_FK`,`fecha_registro`);

--
-- Indices de la tabla `historial_estado_pedido`
--
ALTER TABLE `historial_estado_pedido`
  ADD PRIMARY KEY (`id_historial`),
  ADD KEY `fk_hist_pedido` (`id_pedido_FK`);

--
-- Indices de la tabla `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indices de la tabla `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `movimiento_stock`
--
ALTER TABLE `movimiento_stock`
  ADD PRIMARY KEY (`id_movimiento`),
  ADD KEY `fk_mov_producto` (`id_producto_FK`),
  ADD KEY `fk_mov_pedido` (`id_pedido_FK`);

--
-- Indices de la tabla `pago`
--
ALTER TABLE `pago`
  ADD PRIMARY KEY (`id_pago`),
  ADD UNIQUE KEY `referencia_externa` (`referencia_externa`),
  ADD KEY `fk_pago_pedido` (`id_pedido_FK`);

--
-- Indices de la tabla `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indices de la tabla `pedido`
--
ALTER TABLE `pedido`
  ADD PRIMARY KEY (`id_pedido`),
  ADD KEY `fk_ped_comprador` (`id_comprador_FK`),
  ADD KEY `fk_ped_productor` (`id_productor_FK`),
  ADD KEY `fk_ped_carrito` (`id_carrito_FK`),
  ADD KEY `idx_pedido_estado` (`estado`);

--
-- Indices de la tabla `producto`
--
ALTER TABLE `producto`
  ADD PRIMARY KEY (`id_producto`),
  ADD KEY `fk_prod_productor` (`id_productor_FK`),
  ADD KEY `fk_prod_categoria` (`id_categoria_FK`),
  ADD KEY `idx_producto_nombre` (`nombre`),
  ADD KEY `idx_producto_estado` (`estado`);

--
-- Indices de la tabla `promocion`
--
ALTER TABLE `promocion`
  ADD PRIMARY KEY (`id_promocion`),
  ADD KEY `fk_promo_producto` (`id_producto_FK`);

--
-- Indices de la tabla `rol`
--
ALTER TABLE `rol`
  ADD PRIMARY KEY (`id_rol`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indices de la tabla `transporte`
--
ALTER TABLE `transporte`
  ADD PRIMARY KEY (`id_transporte`),
  ADD UNIQUE KEY `id_venta_FK` (`id_venta_FK`),
  ADD KEY `fk_tr_vehiculo` (`id_vehiculo_FK`);

--
-- Indices de la tabla `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- Indices de la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `documento` (`documento`),
  ADD UNIQUE KEY `correo` (`correo`);

--
-- Indices de la tabla `usuario_rol`
--
ALTER TABLE `usuario_rol`
  ADD PRIMARY KEY (`id_usuario_FK`,`id_rol_FK`),
  ADD KEY `fk_ur_rol` (`id_rol_FK`);

--
-- Indices de la tabla `vehiculo`
--
ALTER TABLE `vehiculo`
  ADD PRIMARY KEY (`id_vehiculo`),
  ADD UNIQUE KEY `placa` (`placa`),
  ADD KEY `fk_veh_conductor` (`id_conductor_FK`);

--
-- Indices de la tabla `venta`
--
ALTER TABLE `venta`
  ADD PRIMARY KEY (`id_venta`),
  ADD UNIQUE KEY `id_pedido_FK` (`id_pedido_FK`),
  ADD UNIQUE KEY `id_pago_FK` (`id_pago_FK`),
  ADD UNIQUE KEY `numero_comprobante` (`numero_comprobante`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `calificacion`
--
ALTER TABLE `calificacion`
  MODIFY `id_calificacion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `carrito`
--
ALTER TABLE `carrito`
  MODIFY `id_carrito` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `categoria`
--
ALTER TABLE `categoria`
  MODIFY `id_categoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `detalle_carrito`
--
ALTER TABLE `detalle_carrito`
  MODIFY `id_detalle_carrito` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  MODIFY `id_detalle_pedido` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `gps_seguimiento`
--
ALTER TABLE `gps_seguimiento`
  MODIFY `id_gps` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `historial_estado_pedido`
--
ALTER TABLE `historial_estado_pedido`
  MODIFY `id_historial` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `movimiento_stock`
--
ALTER TABLE `movimiento_stock`
  MODIFY `id_movimiento` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT de la tabla `pago`
--
ALTER TABLE `pago`
  MODIFY `id_pago` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `pedido`
--
ALTER TABLE `pedido`
  MODIFY `id_pedido` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `producto`
--
ALTER TABLE `producto`
  MODIFY `id_producto` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `promocion`
--
ALTER TABLE `promocion`
  MODIFY `id_promocion` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `rol`
--
ALTER TABLE `rol`
  MODIFY `id_rol` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `transporte`
--
ALTER TABLE `transporte`
  MODIFY `id_transporte` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `usuario`
--
ALTER TABLE `usuario`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `vehiculo`
--
ALTER TABLE `vehiculo`
  MODIFY `id_vehiculo` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `venta`
--
ALTER TABLE `venta`
  MODIFY `id_venta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `calificacion`
--
ALTER TABLE `calificacion`
  ADD CONSTRAINT `fk_cal_venta` FOREIGN KEY (`id_venta_FK`) REFERENCES `venta` (`id_venta`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `carrito`
--
ALTER TABLE `carrito`
  ADD CONSTRAINT `fk_carrito_comprador` FOREIGN KEY (`id_comprador_FK`) REFERENCES `usuario` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `detalle_carrito`
--
ALTER TABLE `detalle_carrito`
  ADD CONSTRAINT `fk_dc_carrito` FOREIGN KEY (`id_carrito_FK`) REFERENCES `carrito` (`id_carrito`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_dc_producto` FOREIGN KEY (`id_producto_FK`) REFERENCES `producto` (`id_producto`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `detalle_pedido`
--
ALTER TABLE `detalle_pedido`
  ADD CONSTRAINT `fk_dp_pedido` FOREIGN KEY (`id_pedido_FK`) REFERENCES `pedido` (`id_pedido`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_dp_producto` FOREIGN KEY (`id_producto_FK`) REFERENCES `producto` (`id_producto`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `gps_seguimiento`
--
ALTER TABLE `gps_seguimiento`
  ADD CONSTRAINT `fk_gps_transporte` FOREIGN KEY (`id_transporte_FK`) REFERENCES `transporte` (`id_transporte`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `historial_estado_pedido`
--
ALTER TABLE `historial_estado_pedido`
  ADD CONSTRAINT `fk_hist_pedido` FOREIGN KEY (`id_pedido_FK`) REFERENCES `pedido` (`id_pedido`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `movimiento_stock`
--
ALTER TABLE `movimiento_stock`
  ADD CONSTRAINT `fk_mov_pedido` FOREIGN KEY (`id_pedido_FK`) REFERENCES `pedido` (`id_pedido`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_mov_producto` FOREIGN KEY (`id_producto_FK`) REFERENCES `producto` (`id_producto`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `pago`
--
ALTER TABLE `pago`
  ADD CONSTRAINT `fk_pago_pedido` FOREIGN KEY (`id_pedido_FK`) REFERENCES `pedido` (`id_pedido`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `pedido`
--
ALTER TABLE `pedido`
  ADD CONSTRAINT `fk_ped_carrito` FOREIGN KEY (`id_carrito_FK`) REFERENCES `carrito` (`id_carrito`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_ped_comprador` FOREIGN KEY (`id_comprador_FK`) REFERENCES `usuario` (`id_usuario`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_ped_productor` FOREIGN KEY (`id_productor_FK`) REFERENCES `usuario` (`id_usuario`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `producto`
--
ALTER TABLE `producto`
  ADD CONSTRAINT `fk_prod_categoria` FOREIGN KEY (`id_categoria_FK`) REFERENCES `categoria` (`id_categoria`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_prod_productor` FOREIGN KEY (`id_productor_FK`) REFERENCES `usuario` (`id_usuario`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `promocion`
--
ALTER TABLE `promocion`
  ADD CONSTRAINT `fk_promo_producto` FOREIGN KEY (`id_producto_FK`) REFERENCES `producto` (`id_producto`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `transporte`
--
ALTER TABLE `transporte`
  ADD CONSTRAINT `fk_tr_vehiculo` FOREIGN KEY (`id_vehiculo_FK`) REFERENCES `vehiculo` (`id_vehiculo`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_tr_venta` FOREIGN KEY (`id_venta_FK`) REFERENCES `venta` (`id_venta`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `usuario_rol`
--
ALTER TABLE `usuario_rol`
  ADD CONSTRAINT `fk_ur_rol` FOREIGN KEY (`id_rol_FK`) REFERENCES `rol` (`id_rol`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_ur_usuario` FOREIGN KEY (`id_usuario_FK`) REFERENCES `usuario` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `vehiculo`
--
ALTER TABLE `vehiculo`
  ADD CONSTRAINT `fk_veh_conductor` FOREIGN KEY (`id_conductor_FK`) REFERENCES `usuario` (`id_usuario`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `venta`
--
ALTER TABLE `venta`
  ADD CONSTRAINT `fk_venta_pago` FOREIGN KEY (`id_pago_FK`) REFERENCES `pago` (`id_pago`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_venta_pedido` FOREIGN KEY (`id_pedido_FK`) REFERENCES `pedido` (`id_pedido`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
