/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: postgres/10_prueba_v9.sql · Entrega E3 (portabilidad, opcional C6)
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: PostgreSQL (SQL Editor de Supabase o laboratorio NestJS con PGlite)
   Contenido: prueba V9: el caso de T05 en PostgreSQL
   ========================================================================== */

-- Se ejecuta por partes en el SQL Editor (seleccionar cada parte y Run), porque el editor
-- se detiene en el primer error.

-- Parte 1 · estado antes. Resultado esperado con 02_datos.sql:
--   pedido 1 PAGADO · pedido 13 RECIBIDO
SELECT id_pedido, estado FROM pedido WHERE id_pedido IN (1, 13) ORDER BY id_pedido;

-- Parte 2 · T05: la sentencia toca el pedido 13 (permitido) y el 1 (no permitido).
-- Resultado esperado:
--   ERROR: P0001: El pedido 1 está PAGADO y no puede pasar a CANCELADO.
--   HINT:  Equivale a ORA-20020 en Oracle
--   CONTEXT: PL/pgSQL function fn_pedido_validar() line ... at RAISE
UPDATE pedido SET estado = 'CANCELADO' WHERE id_pedido IN (13, 1);

-- Parte 3 · la fila no cambia y la sentencia completa se deshizo. Resultado esperado:
--   pedido 1 PAGADO · pedido 13 RECIBIDO (igual que en la parte 1)
SELECT id_pedido, estado FROM pedido WHERE id_pedido IN (1, 13) ORDER BY id_pedido;

-- Parte 4 · R05 en PostgreSQL. Resultado esperado:
--   ERROR: P0001: La mesa 15 está fuera de servicio y no recibe pedidos.
INSERT INTO pedido (id_pedido, id_mesa, observacion) VALUES (17, 15, 'Pedido de prueba');

-- Parte 5 · caso que sí cumple, con mantenimiento. Resultado esperado:
--   UPDATE 1 · pedido 9 PAGADO con metodo_pago NEQUI (llegó '  nequi ')
UPDATE pedido SET estado = 'PAGADO', metodo_pago = '  nequi ' WHERE id_pedido = 9;
SELECT id_pedido, estado, metodo_pago FROM pedido WHERE id_pedido = 9;
