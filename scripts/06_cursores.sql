/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 06_cursores.sql · Entrega E2
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Un cursor explícito y un cursor FOR que producen un reporte
   ========================================================================== */

SET SERVEROUTPUT ON;


-- R09 · La cuenta abierta de una mesa reúne las líneas de sus pedidos que no están
--       PAGADO ni CANCELADO; si no hay ninguna, la mesa no tiene cuenta abierta
-- Tablas: pedido, mesa, detalle_pedido, producto (JOIN de cuatro tablas)
-- Cursor: explícito con parámetro p_numero_mesa; OPEN, FETCH, CLOSE y %NOTFOUND, %ROWCOUNT
-- Casos: T21 mesa 10 (caso ordinario) y T22 mesa 1 (caso límite: conjunto vacío)
-- Resultado esperado con 02_datos.sql:
--   Cuenta abierta de la mesa 10
--     Pedido 11 (EN_PREPARACION): 1 x Sweet Bacon = 42000
--     Pedido 11 (EN_PREPARACION): 1 x Hamburguesa Gourmet = 38000
--     Pedido 11 (EN_PREPARACION): 1 x Hamburguesa Mega Gorda = 28000
--   T21 · mesa 10: 3 líneas, total por cobrar 108000
--   Cuenta abierta de la mesa 1
--   T22 · mesa 1: sin cuenta abierta (0 líneas)
DECLARE
  CURSOR c_cuenta_mesa (p_numero_mesa mesa.numero%TYPE) IS
    SELECT ped.id_pedido,
           ped.estado        AS estado_pedido,
           pr.nombre       AS plato,
           d.cantidad      AS unidades,
           d.cantidad * d.precio_unitario AS subtotal
      FROM pedido ped
      JOIN mesa mes            ON mes.id_mesa      = ped.id_mesa
      JOIN detalle_pedido d  ON d.id_pedido    = ped.id_pedido
      JOIN producto pr       ON pr.id_producto = d.id_producto
     WHERE mes.numero = p_numero_mesa
       AND ped.estado NOT IN ('PAGADO', 'CANCELADO')
     ORDER BY ped.id_pedido, d.linea;

  r_linea_cuenta c_cuenta_mesa%ROWTYPE;

  PROCEDURE mostrar_cuenta (p_caso IN VARCHAR2, p_mesa IN mesa.numero%TYPE) IS
    v_total_cuenta NUMBER := 0;
    v_lineas_leidas PLS_INTEGER;
  BEGIN
    DBMS_OUTPUT.PUT_LINE('Cuenta abierta de la mesa ' || p_mesa);
    OPEN c_cuenta_mesa(p_mesa);
    LOOP
      FETCH c_cuenta_mesa INTO r_linea_cuenta;
      EXIT WHEN c_cuenta_mesa%NOTFOUND;
      v_total_cuenta := v_total_cuenta + r_linea_cuenta.subtotal;
      DBMS_OUTPUT.PUT_LINE('  Pedido ' || r_linea_cuenta.id_pedido
        || ' (' || r_linea_cuenta.estado_pedido || '): '
        || r_linea_cuenta.unidades || ' x ' || r_linea_cuenta.plato
        || ' = ' || r_linea_cuenta.subtotal);
    END LOOP;
    v_lineas_leidas := c_cuenta_mesa%ROWCOUNT;
    CLOSE c_cuenta_mesa;

    IF v_lineas_leidas = 0 THEN
      DBMS_OUTPUT.PUT_LINE(p_caso || ' · mesa ' || p_mesa || ': sin cuenta abierta (0 líneas)');
    ELSE
      DBMS_OUTPUT.PUT_LINE(p_caso || ' · mesa ' || p_mesa || ': ' || v_lineas_leidas
        || ' líneas, total por cobrar ' || v_total_cuenta);
    END IF;
  END mostrar_cuenta;
BEGIN
  mostrar_cuenta('T21', 10);
  mostrar_cuenta('T22', 1);
END;
/


-- R10 · Las ventas del restaurante solo cuentan los pedidos PAGADO
-- Tablas: pedido, detalle_pedido, producto (JOIN de tres tablas)
-- Cursor: cursor FOR sobre el cursor declarado c_ventas_categoria
-- Caso: T23 reporte de ventas por sección del menú
-- Resultado esperado con 02_datos.sql:
--   Ventas pagadas por sección del menú
--     HAMBURGUESA: 4 pedidos, 27 unidades, 844000
--     SALCHIPAPA: 4 pedidos, 5 unidades, 330000
--     PATACONAZO: 2 pedidos, 4 unidades, 132000
--     CHUZO: 2 pedidos, 2 unidades, 92000
--     PAPA-COM: 1 pedidos, 1 unidades, 50000
--   T23 · 5 secciones con ventas, total vendido 1448000
DECLARE
  CURSOR c_ventas_categoria IS
    SELECT pr.categoria                       AS seccion,
           COUNT(DISTINCT ped.id_pedido)        AS pedidos_pagados,
           SUM(d.cantidad)                    AS unidades_vendidas,
           SUM(d.cantidad * d.precio_unitario) AS vendido
      FROM pedido ped
      JOIN detalle_pedido d ON d.id_pedido    = ped.id_pedido
      JOIN producto pr      ON pr.id_producto = d.id_producto
     WHERE ped.estado = 'PAGADO'
     GROUP BY pr.categoria
     ORDER BY vendido DESC, pr.categoria;

  v_secciones     PLS_INTEGER := 0;
  v_total_general NUMBER      := 0;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Ventas pagadas por sección del menú');
  FOR r_venta IN c_ventas_categoria LOOP
    v_secciones     := v_secciones + 1;
    v_total_general := v_total_general + r_venta.vendido;
    DBMS_OUTPUT.PUT_LINE('  ' || r_venta.seccion || ': ' || r_venta.pedidos_pagados || ' pedidos, '
      || r_venta.unidades_vendidas || ' unidades, ' || r_venta.vendido);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('T23 · ' || v_secciones || ' secciones con ventas, total vendido ' || v_total_general);
END;
/
