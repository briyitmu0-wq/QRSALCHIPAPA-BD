/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 03_validaciones.sql · Entrega E1
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Bloques anónimos de validación, uno por regla de negocio (R01, R02)
   ========================================================================== */

SET SERVEROUTPUT ON;

-- R01 · El total de un pedido es la suma de cantidad × precio_unitario de todas sus líneas
-- Tablas: detalle_pedido (lee)
-- Resultado esperado con 02_datos.sql: R01 · Pedido 5 · Líneas: 2 · Total: 750000
DECLARE
  c_pedido_revisado CONSTANT NUMBER(8) := 5;
  v_lineas          PLS_INTEGER;
  v_total_pedido    NUMBER(10);
BEGIN
  SELECT COUNT(*), NVL(SUM(dp.cantidad * dp.precio_unitario), 0)
    INTO v_lineas, v_total_pedido
    FROM detalle_pedido dp
   WHERE dp.id_pedido = c_pedido_revisado;
  DBMS_OUTPUT.PUT_LINE('R01 · Pedido ' || c_pedido_revisado
                       || ' · Líneas: ' || v_lineas
                       || ' · Total: ' || v_total_pedido);
END;
/

-- R02 · Un producto no se puede ofrecer en el menú QR si alguno de sus ingredientes está agotado
-- Tablas: producto_ingrediente, ingrediente (lee)
-- Resultado esperado con 02_datos.sql: R02 · Productos con ingrediente agotado: 5
DECLARE
  c_existencia_agotada CONSTANT NUMBER(8,2) := 0;
  v_productos_afectados PLS_INTEGER;
BEGIN
  SELECT COUNT(DISTINCT pi.id_producto)
    INTO v_productos_afectados
    FROM producto_ingrediente pi
    JOIN ingrediente i ON i.id_ingrediente = pi.id_ingrediente
   WHERE i.existencia <= c_existencia_agotada;
  DBMS_OUTPUT.PUT_LINE('R02 · Productos con ingrediente agotado: ' || v_productos_afectados);
END;
/
