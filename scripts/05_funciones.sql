/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 05_funciones.sql · Entrega E2
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Al menos 2 funciones invocables desde SQL
   ========================================================================== */

SET SERVEROUTPUT ON;

-- Las dos funciones solo consultan (no ejecutan INSERT, UPDATE ni DELETE), por eso
-- se pueden llamar desde una sentencia SELECT. Tienen RETURN en todas las ramas,
-- también en el manejador de NO_DATA_FOUND.


-- R01 · El total de un pedido es la suma de cantidad × precio_unitario de sus líneas
-- Tablas: pedido, detalle_pedido (leen)
-- Parámetros: p_id_pedido IN · Devuelve NUMBER: el total; 0 si el pedido no tiene líneas;
--             NULL si el pedido no existe
-- Excepciones: NO_DATA_FOUND (predefinida) controlada: devuelve NULL
-- Resultado esperado con 02_datos.sql: ver los casos T16 y T17 al final del script
CREATE OR REPLACE FUNCTION fn_total_pedido (
  p_id_pedido IN pedido.id_pedido%TYPE
) RETURN NUMBER IS
  v_pedido_encontrado pedido.id_pedido%TYPE;
  v_total_lineas      NUMBER;
BEGIN
  SELECT ped.id_pedido
    INTO v_pedido_encontrado
    FROM pedido ped
   WHERE ped.id_pedido = p_id_pedido;

  SELECT NVL(SUM(d.cantidad * d.precio_unitario), 0)
    INTO v_total_lineas
    FROM detalle_pedido d
   WHERE d.id_pedido = v_pedido_encontrado;

  RETURN v_total_lineas;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
END fn_total_pedido;
/


-- R02 · Un plato se puede pedir solo si está disponible y ninguno de sus ingredientes
--       está agotado (existencia <= 0)
-- Tablas: producto, producto_ingrediente, ingrediente (leen)
-- Parámetros: p_id_producto IN · Devuelve VARCHAR2: 'S' si se puede pedir, 'N' si no
--             o si el producto no existe
-- Excepciones: NO_DATA_FOUND (predefinida) controlada: devuelve 'N'
-- Resultado esperado con 02_datos.sql: ver los casos T18 a T20 al final del script
CREATE OR REPLACE FUNCTION fn_se_puede_pedir (
  p_id_producto IN producto.id_producto%TYPE
) RETURN VARCHAR2 IS
  v_disponible_hoy producto.disponible%TYPE;
  v_agotados       PLS_INTEGER;
BEGIN
  SELECT pr.disponible
    INTO v_disponible_hoy
    FROM producto pr
   WHERE pr.id_producto = p_id_producto;

  IF v_disponible_hoy = 'N' THEN
    RETURN 'N';
  END IF;

  SELECT COUNT(*)
    INTO v_agotados
    FROM producto_ingrediente pi
    JOIN ingrediente i ON i.id_ingrediente = pi.id_ingrediente
   WHERE pi.id_producto = p_id_producto
     AND i.existencia <= 0;

  IF v_agotados > 0 THEN
    RETURN 'N';
  ELSE
    RETURN 'S';
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN 'N';
END fn_se_puede_pedir;
/


/* ----------------------------------------------------------------------------
   Invocación de las funciones desde SQL: casos de la matriz de pruebas
   -------------------------------------------------------------------------- */

-- T16 · R01 · fn_total_pedido invocada en la cláusula SELECT · caso ordinario
-- Tablas: pedido, detalle_pedido
-- Resultado esperado con 02_datos.sql (pedidos PAGADO: 1, 2, 3, 4, 5, 6 y 8):
--   T16 · pedido 5: 750000
--   T16 · 7 pedidos pagados suman 1448000
DECLARE
  v_total_cinco   NUMBER;
  v_pagados       PLS_INTEGER;
  v_suma_pagados  NUMBER;
BEGIN
  SELECT fn_total_pedido(ped.id_pedido)
    INTO v_total_cinco
    FROM pedido ped
   WHERE ped.id_pedido = 5;
  DBMS_OUTPUT.PUT_LINE('T16 · pedido 5: ' || v_total_cinco);

  SELECT COUNT(*), SUM(fn_total_pedido(ped.id_pedido))
    INTO v_pagados, v_suma_pagados
    FROM pedido ped
   WHERE ped.estado = 'PAGADO';
  DBMS_OUTPUT.PUT_LINE('T16 · ' || v_pagados || ' pedidos pagados suman ' || v_suma_pagados);
END;
/

-- T17 · R01 · fn_total_pedido · caso límite: pedido inexistente (NO_DATA_FOUND controlada)
-- Tablas: pedido
-- Resultado esperado con 02_datos.sql:
--   T17 · pedido 99: NULL
DECLARE
  v_total_inexistente NUMBER;
BEGIN
  SELECT fn_total_pedido(99) INTO v_total_inexistente FROM dual;
  DBMS_OUTPUT.PUT_LINE('T17 · pedido 99: ' || NVL(TO_CHAR(v_total_inexistente), 'NULL'));
END;
/

-- T18 · R02 · fn_se_puede_pedir invocada en la cláusula WHERE · caso ordinario
-- Tablas: producto, producto_ingrediente, ingrediente
-- Resultado esperado con 02_datos.sql (22 platos; no se pueden pedir 2, 9, 12, 15 y 20):
--   T18 · platos que se pueden pedir: 17 de 22
DECLARE
  v_pedibles PLS_INTEGER;
  v_platos   PLS_INTEGER;
BEGIN
  SELECT COUNT(*)
    INTO v_pedibles
    FROM producto pr
   WHERE fn_se_puede_pedir(pr.id_producto) = 'S';
  SELECT COUNT(*) INTO v_platos FROM producto;
  DBMS_OUTPUT.PUT_LINE('T18 · platos que se pueden pedir: ' || v_pedibles || ' de ' || v_platos);
END;
/

-- T19 · R02 · fn_se_puede_pedir en WHERE · caso límite: los platos que NO se pueden pedir
-- Tablas: producto, producto_ingrediente, ingrediente
-- Resultado esperado con 02_datos.sql:
--   T19 · no se pueden pedir: Maxipapa-Com, Chuzo MaxPorky, Jumbo Familiar, Miti-Miti, Hamburguesa Porky Burger
DECLARE
  v_lista_platos VARCHAR2(400);
BEGIN
  SELECT LISTAGG(pr.nombre, ', ') WITHIN GROUP (ORDER BY pr.id_producto)
    INTO v_lista_platos
    FROM producto pr
   WHERE fn_se_puede_pedir(pr.id_producto) = 'N';
  DBMS_OUTPUT.PUT_LINE('T19 · no se pueden pedir: ' || v_lista_platos);
END;
/

-- T20 · R02 · fn_se_puede_pedir · caso límite: producto inexistente (NO_DATA_FOUND controlada)
-- Tablas: producto
-- Resultado esperado con 02_datos.sql:
--   T20 · producto 7: S · producto 999: N
DECLARE
  v_respuesta_siete VARCHAR2(1);
  v_respuesta_falso VARCHAR2(1);
BEGIN
  SELECT fn_se_puede_pedir(7), fn_se_puede_pedir(999)
    INTO v_respuesta_siete, v_respuesta_falso
    FROM dual;
  DBMS_OUTPUT.PUT_LINE('T20 · producto 7: ' || v_respuesta_siete || ' · producto 999: ' || v_respuesta_falso);
END;
/
