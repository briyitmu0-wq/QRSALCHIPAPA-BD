/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 02_datos.sql · Entrega E1
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: INSERT con mínimo 15 filas por tabla, casos límite incluidos, y COMMIT
   ========================================================================== */


-- Datos reales del menú publicado por Max Gordo's (nombres y precios de octubre de 2026).
-- Fechas fijas con TO_DATE, nunca SYSDATE: los resultados esperados de 03 dependen de ellas.

-- mesa (15 filas)
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (1, 1, 'QR-MG-01', 2, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (2, 2, 'QR-MG-02', 2, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (3, 3, 'QR-MG-03', 4, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (4, 4, 'QR-MG-04', 4, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (5, 5, 'QR-MG-05', 4, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (6, 6, 'QR-MG-06', 4, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (7, 7, 'QR-MG-07', 6, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (8, 8, 'QR-MG-08', 6, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (9, 9, 'QR-MG-09', 4, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (10, 10, 'QR-MG-10', 4, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (11, 11, 'QR-MG-11', 2, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (12, 12, 'QR-MG-12', 2, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (13, 13, 'QR-MG-13', 8, 'ACTIVA');
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (14, 14, 'QR-MG-14', 4, 'ACTIVA');
-- caso límite: mesa fuera de servicio
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (15, 15, 'QR-MG-15', 4, 'INACTIVA');

-- producto (22 filas)
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (1, 'Papa-Com Especial', 'PAPA-COM', 50000, 'S', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (2, 'Maxipapa-Com', 'PAPA-COM', 48000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (3, 'Patacon Especial Max Gordo''s', 'PATACONAZO', 46000, 'S', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (4, 'Patacón Mixto', 'PATACONAZO', 40000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (5, 'Patacon de Pollo', 'PATACONAZO', 30000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (6, 'Patacon Suizo', 'PATACONAZO', 28000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (7, 'Chuzo Especial Max Gordo''s', 'CHUZO', 52000, 'S', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (8, 'Chuzo Mister Gordos', 'CHUZO', 42000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (9, 'Chuzo MaxPorky', 'CHUZO', 40000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (10, 'Chuzo Mixto', 'CHUZO', 40000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (11, 'Chuzo de Pollo', 'CHUZO', 32000, 'N', 'S');
-- caso límite: producto no disponible
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (12, 'Jumbo Familiar', 'SALCHIPAPA', 108000, 'N', 'N');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (13, 'Gordos Grille', 'SALCHIPAPA', 76000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (14, 'Maxitodo Especial', 'SALCHIPAPA', 75000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (15, 'Miti-Miti', 'SALCHIPAPA', 64000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (16, 'Salchimixta Gold', 'SALCHIPAPA', 54000, 'S', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (17, 'Especial Max Gordos', 'SALCHIPAPA', 50000, 'S', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (18, 'Sweet Bacon', 'HAMBURGUESA', 42000, 'S', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (19, 'Hamburguesa Gourmet', 'HAMBURGUESA', 38000, 'S', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (20, 'Hamburguesa Porky Burger', 'HAMBURGUESA', 32000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (21, 'Hamburguesa La Lider', 'HAMBURGUESA', 30000, 'N', 'S');
INSERT INTO producto (id_producto, nombre, categoria, precio, destacado, disponible) VALUES (22, 'Hamburguesa Mega Gorda', 'HAMBURGUESA', 28000, 'N', 'S');

-- ingrediente (20 filas)
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (1, 'Pollo', 'KG', 25);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (2, 'Carne de res', 'KG', 20);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (3, 'Chorizo artesanal', 'UND', 80);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (4, 'Butifarra', 'UND', 60);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (5, 'Salchicha suiza', 'UND', 70);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (6, 'Jamón', 'KG', 5);
-- caso límite: existencia en 0 (R02)
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (7, 'Bondiola de cerdo', 'KG', 0);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (8, 'Tocineta', 'KG', 6);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (9, 'Queso costeño', 'KG', 8);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (10, 'Queso cheddar', 'UND', 120);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (11, 'Maíz tierno', 'KG', 10);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (12, 'Lechuga', 'UND', 15);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (13, 'Bollo limpio', 'UND', 40);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (14, 'Plátano verde', 'UND', 50);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (15, 'Papa a la francesa', 'KG', 30);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (16, 'Carne de hamburguesa', 'UND', 45);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (17, 'Salsa tártara', 'L', 4);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (18, 'Pan de hamburguesa', 'UND', 50);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (19, 'Salchicha ranchera', 'UND', 40);
INSERT INTO ingrediente (id_ingrediente, nombre, unidad, existencia) VALUES (20, 'Salsa ranch', 'L', 3);

-- producto_ingrediente (120 filas, según la descripción de cada plato en el menú)
-- Papa-Com Especial
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (1, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (1, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (1, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (1, 6);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (1, 14);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (1, 15);
-- Maxipapa-Com
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (2, 7);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (2, 5);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (2, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (2, 4);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (2, 6);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (2, 14);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (2, 15);
-- Patacon Especial Max Gordo's
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (3, 5);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (3, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (3, 4);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (3, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (3, 11);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (3, 14);
-- Patacón Mixto
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (4, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (4, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (4, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (4, 17);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (4, 9);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (4, 14);
-- Patacon de Pollo
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (5, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (5, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (5, 17);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (5, 9);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (5, 14);
-- Patacon Suizo
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (6, 5);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (6, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (6, 17);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (6, 9);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (6, 14);
-- Chuzo Especial Max Gordo's
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (7, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (7, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (7, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (7, 4);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (7, 13);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (7, 11);
-- Chuzo Mister Gordos
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (8, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (8, 4);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (8, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (8, 13);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (8, 11);
-- Chuzo MaxPorky
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (9, 7);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (9, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (9, 8);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (9, 13);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (9, 11);
-- Chuzo Mixto
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (10, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (10, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (10, 13);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (10, 9);
-- Chuzo de Pollo
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (11, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (11, 13);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (11, 9);
-- Jumbo Familiar
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 7);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 5);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 4);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 15);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 8);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 13);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (12, 17);
-- Gordos Grille
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (13, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (13, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (13, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (13, 11);
-- Maxitodo Especial
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (14, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (14, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (14, 15);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (14, 13);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (14, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (14, 17);
-- Miti-Miti
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (15, 7);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (15, 15);
-- Salchimixta Gold
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (16, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (16, 2);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (16, 19);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (16, 6);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (16, 15);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (16, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (16, 8);
-- Especial Max Gordos
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (17, 1);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (17, 5);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (17, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (17, 4);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (17, 15);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (17, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (17, 17);
-- Sweet Bacon
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (18, 16);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (18, 10);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (18, 8);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (18, 20);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (18, 18);
-- Hamburguesa Gourmet
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (19, 16);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (19, 10);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (19, 20);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (19, 18);
-- Hamburguesa Porky Burger
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (20, 16);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (20, 7);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (20, 10);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (20, 8);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (20, 20);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (20, 18);
-- Hamburguesa La Lider
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (21, 16);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (21, 10);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (21, 3);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (21, 18);
-- Hamburguesa Mega Gorda
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (22, 16);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (22, 8);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (22, 10);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (22, 20);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (22, 12);
INSERT INTO producto_ingrediente (id_producto, id_ingrediente) VALUES (22, 18);

-- pedido (15 filas)
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (1, 3, TO_DATE('2026-10-16 19:05', 'YYYY-MM-DD HH24:MI'), 'PAGADO', 'NEQUI', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (2, 7, TO_DATE('2026-10-16 19:20', 'YYYY-MM-DD HH24:MI'), 'PAGADO', 'EFECTIVO', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (3, 1, TO_DATE('2026-10-16 19:42', 'YYYY-MM-DD HH24:MI'), 'PAGADO', 'TARJETA', 'Hamburguesa sin cebolla');
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (4, 4, TO_DATE('2026-10-16 20:10', 'YYYY-MM-DD HH24:MI'), 'PAGADO', 'DAVIPLATA', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (5, 13, TO_DATE('2026-10-16 20:35', 'YYYY-MM-DD HH24:MI'), 'PAGADO', 'EFECTIVO', 'Mesa de cumpleaños');
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (6, 5, TO_DATE('2026-10-17 18:50', 'YYYY-MM-DD HH24:MI'), 'PAGADO', 'NEQUI', NULL);
-- caso límite: pedido cancelado
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (7, 2, TO_DATE('2026-10-17 19:15', 'YYYY-MM-DD HH24:MI'), 'CANCELADO', NULL, 'El cliente se retiró');
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (8, 9, TO_DATE('2026-10-17 19:30', 'YYYY-MM-DD HH24:MI'), 'PAGADO', 'TARJETA', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (9, 6, TO_DATE('2026-10-17 20:05', 'YYYY-MM-DD HH24:MI'), 'ENTREGADO', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (10, 8, TO_DATE('2026-10-17 20:40', 'YYYY-MM-DD HH24:MI'), 'ENTREGADO', NULL, 'Salsas aparte');
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (11, 10, TO_DATE('2026-10-18 19:00', 'YYYY-MM-DD HH24:MI'), 'EN_PREPARACION', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (12, 3, TO_DATE('2026-10-18 19:10', 'YYYY-MM-DD HH24:MI'), 'EN_PREPARACION', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (13, 11, TO_DATE('2026-10-18 19:25', 'YYYY-MM-DD HH24:MI'), 'RECIBIDO', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (14, 12, TO_DATE('2026-10-18 19:30', 'YYYY-MM-DD HH24:MI'), 'RECIBIDO', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (15, 14, TO_DATE('2026-10-18 19:45', 'YYYY-MM-DD HH24:MI'), 'RECIBIDO', NULL, NULL);

-- detalle_pedido (28 filas; precio_unitario = precio del producto al momento del pedido)
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (1, 1, 7, 1, 52000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (1, 2, 18, 2, 42000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (1, 3, 5, 1, 30000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (2, 1, 13, 1, 76000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (2, 2, 22, 3, 28000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (3, 1, 19, 2, 38000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (4, 1, 16, 1, 54000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (4, 2, 10, 1, 40000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (5, 1, 14, 2, 75000);
-- caso límite: cantidad máxima permitida (R03)
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (5, 2, 21, 20, 30000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (6, 1, 3, 1, 46000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (6, 2, 6, 2, 28000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (7, 1, 8, 1, 42000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (8, 1, 1, 1, 50000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (8, 2, 17, 1, 50000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (9, 1, 11, 2, 32000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (9, 2, 4, 1, 40000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (10, 1, 15, 1, 64000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (10, 2, 20, 2, 32000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (11, 1, 18, 1, 42000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (11, 2, 19, 1, 38000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (11, 3, 22, 1, 28000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (12, 1, 9, 1, 40000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (13, 1, 5, 1, 30000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (13, 2, 6, 1, 28000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (14, 1, 2, 1, 48000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (15, 1, 16, 2, 54000);
INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario) VALUES (15, 2, 7, 1, 52000);

COMMIT;
