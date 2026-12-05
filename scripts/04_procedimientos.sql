/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 04_procedimientos.sql · Entrega E2
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: Al menos 4 procedimientos con parámetros IN, OUT o IN OUT
   ========================================================================== */

SET SERVEROUTPUT ON;

-- Errores propios que levantan los procedimientos (RAISE_APPLICATION_ERROR):
--   -20001 mesa fuera de servicio          -20005 el pedido no existe
--   -20002 el código QR no existe           -20006 el pedido ya no está RECIBIDO
--   -20003 cambio de estado no permitido    -20007 cantidad de reposición no positiva
--   -20004 falta el método de pago          -20008 el producto no existe
-- Los procedimientos no hacen COMMIT: confirma quien los llama. Cada bloque de
-- prueba termina en ROLLBACK para que los datos sigan iguales a 02_datos.sql y
-- los resultados esperados de 05 y 06 no cambien.


-- R05 · Solo se registran pedidos en mesas ACTIVAS y con productos disponibles.
--       Este procedimiento cubre la mesa: el pedido se abre solo desde el QR de una mesa existente y ACTIVA
-- Tablas: mesa (lee), pedido (inserta)
-- Parámetros: p_codigo_qr IN, p_observacion IN con DEFAULT NULL, p_id_pedido OUT
-- Excepciones: NO_DATA_FOUND (predefinida) convertida en -20002; -20001 si la mesa está INACTIVA
-- Resultado esperado con 02_datos.sql: ver los casos T01 a T03 al final del script
CREATE OR REPLACE PROCEDURE pr_crear_pedido (
  p_codigo_qr   IN  mesa.codigo_qr%TYPE,
  p_observacion IN  pedido.observacion%TYPE DEFAULT NULL,
  p_id_pedido   OUT pedido.id_pedido%TYPE
) IS
  v_id_mesa     mesa.id_mesa%TYPE;
  v_numero_mesa mesa.numero%TYPE;
  v_estado_mesa mesa.estado%TYPE;
BEGIN
  SELECT mes.id_mesa, mes.numero, mes.estado
    INTO v_id_mesa, v_numero_mesa, v_estado_mesa
    FROM mesa mes
   WHERE mes.codigo_qr = UPPER(TRIM(p_codigo_qr));

  IF v_estado_mesa <> 'ACTIVA' THEN
    RAISE_APPLICATION_ERROR(-20001,
      'La mesa ' || v_numero_mesa || ' está fuera de servicio y no recibe pedidos.');
  END IF;

  SELECT NVL(MAX(ped.id_pedido), 0) + 1
    INTO p_id_pedido
    FROM pedido ped;

  INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion)
  VALUES (p_id_pedido, v_id_mesa, SYSDATE, 'RECIBIDO', NULL, p_observacion);

  DBMS_OUTPUT.PUT_LINE('Pedido ' || p_id_pedido || ' creado en la mesa ' || v_numero_mesa || ' (RECIBIDO)');
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20002,
      'El código QR ' || p_codigo_qr || ' no corresponde a ninguna mesa.');
END pr_crear_pedido;
/


-- R07 · Una línea solo se agrega a un pedido RECIBIDO y con el precio vigente del menú;
--       además aplica R05: nunca se agrega un plato no disponible o con un ingrediente agotado
-- Tablas: pedido, producto, producto_ingrediente, ingrediente (leen), detalle_pedido (inserta)
-- Parámetros: p_id_pedido IN, p_id_producto IN, p_cantidad IN con DEFAULT 1
-- Excepciones: e_producto_agotado (propia, declarada con EXCEPTION y tratada aquí);
--              -20005, -20006 y -20008 con RAISE_APPLICATION_ERROR
-- Resultado esperado con 02_datos.sql: ver los casos T04 a T07 al final del script
CREATE OR REPLACE PROCEDURE pr_agregar_linea (
  p_id_pedido   IN pedido.id_pedido%TYPE,
  p_id_producto IN producto.id_producto%TYPE,
  p_cantidad    IN detalle_pedido.cantidad%TYPE DEFAULT 1
) IS
  e_producto_agotado EXCEPTION;
  v_estado_pedido    pedido.estado%TYPE;
  v_nombre_plato     producto.nombre%TYPE;
  v_precio_vigente   producto.precio%TYPE;
  v_disponible_hoy   producto.disponible%TYPE;
  v_agotados         PLS_INTEGER;
  v_nueva_linea      detalle_pedido.linea%TYPE;
BEGIN
  BEGIN
    SELECT ped.estado
      INTO v_estado_pedido
      FROM pedido ped
     WHERE ped.id_pedido = p_id_pedido;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20005, 'El pedido ' || p_id_pedido || ' no existe.');
  END;

  IF v_estado_pedido <> 'RECIBIDO' THEN
    RAISE_APPLICATION_ERROR(-20006,
      'El pedido ' || p_id_pedido || ' está ' || v_estado_pedido
      || ': solo se agregan platos a pedidos RECIBIDO.');
  END IF;

  BEGIN
    SELECT pr.nombre, pr.precio, pr.disponible
      INTO v_nombre_plato, v_precio_vigente, v_disponible_hoy
      FROM producto pr
     WHERE pr.id_producto = p_id_producto;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20008, 'El producto ' || p_id_producto || ' no existe en el menú.');
  END;

  SELECT COUNT(*)
    INTO v_agotados
    FROM producto_ingrediente pi
    JOIN ingrediente i ON i.id_ingrediente = pi.id_ingrediente
   WHERE pi.id_producto = p_id_producto
     AND i.existencia <= 0;

  IF v_disponible_hoy = 'N' OR v_agotados > 0 THEN
    RAISE e_producto_agotado;
  END IF;

  SELECT NVL(MAX(d.linea), 0) + 1
    INTO v_nueva_linea
    FROM detalle_pedido d
   WHERE d.id_pedido = p_id_pedido;

  INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario)
  VALUES (p_id_pedido, v_nueva_linea, p_id_producto, p_cantidad, v_precio_vigente);

  DBMS_OUTPUT.PUT_LINE('Pedido ' || p_id_pedido || ', línea ' || v_nueva_linea || ': '
    || p_cantidad || ' x ' || v_nombre_plato || ' a ' || v_precio_vigente
    || ' = ' || (p_cantidad * v_precio_vigente));
EXCEPTION
  WHEN e_producto_agotado THEN
    DBMS_OUTPUT.PUT_LINE('Rechazado: ' || v_nombre_plato
      || ' no se puede pedir (no disponible o con ingrediente agotado). El pedido '
      || p_id_pedido || ' no cambia.');
END pr_agregar_linea;
/


-- R06 · El pedido solo toma los estados permitidos y avanza en orden: RECIBIDO -> EN_PREPARACION
--       -> ENTREGADO -> PAGADO; se cancela solo antes de entregarse y para pagarlo se exige
--       uno de los métodos de pago aceptados
-- Tablas: pedido (lee y actualiza)
-- Parámetros: p_id_pedido IN; p_estado IN OUT (entra el estado pedido, sale el estado
--             que quedó guardado); p_metodo_pago IN con DEFAULT NULL
-- Excepciones: -20003 cambio no permitido, -20004 pago sin método, -20005 pedido inexistente
-- Resultado esperado con 02_datos.sql: ver los casos T08 a T12 al final del script
CREATE OR REPLACE PROCEDURE pr_avanzar_estado (
  p_id_pedido   IN     pedido.id_pedido%TYPE,
  p_estado      IN OUT pedido.estado%TYPE,
  p_metodo_pago IN     pedido.metodo_pago%TYPE DEFAULT NULL
) IS
  v_estado_actual pedido.estado%TYPE;
  v_permitido     CHAR(1);
BEGIN
  BEGIN
    SELECT ped.estado
      INTO v_estado_actual
      FROM pedido ped
     WHERE ped.id_pedido = p_id_pedido;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20005, 'El pedido ' || p_id_pedido || ' no existe.');
  END;

  v_permitido := CASE
                   WHEN v_estado_actual = 'RECIBIDO'       AND p_estado IN ('EN_PREPARACION', 'CANCELADO') THEN 'S'
                   WHEN v_estado_actual = 'EN_PREPARACION' AND p_estado IN ('ENTREGADO', 'CANCELADO')      THEN 'S'
                   WHEN v_estado_actual = 'ENTREGADO'      AND p_estado = 'PAGADO'                         THEN 'S'
                   ELSE 'N'
                 END;

  IF v_permitido = 'N' THEN
    RAISE_APPLICATION_ERROR(-20003,
      'El pedido ' || p_id_pedido || ' está ' || v_estado_actual
      || ' y no puede pasar a ' || NVL(p_estado, '(vacío)') || '.');
  ELSIF p_estado = 'PAGADO' AND p_metodo_pago IS NULL THEN
    RAISE_APPLICATION_ERROR(-20004,
      'Para cobrar el pedido ' || p_id_pedido || ' indique el método de pago.');
  END IF;

  UPDATE pedido
     SET estado      = p_estado,
         metodo_pago = CASE WHEN p_estado = 'PAGADO' THEN UPPER(p_metodo_pago) ELSE metodo_pago END
   WHERE id_pedido = p_id_pedido;

  SELECT ped.estado
    INTO p_estado
    FROM pedido ped
   WHERE ped.id_pedido = p_id_pedido;

  DBMS_OUTPUT.PUT_LINE('Pedido ' || p_id_pedido || ': ' || v_estado_actual || ' -> ' || p_estado);
END pr_avanzar_estado;
/


-- R08 · Los ingredientes agotados se reponen con una cantidad positiva; al reponerlos
--       sus platos vuelven a poderse pedir
-- Tablas: ingrediente (lee y actualiza)
-- Parámetros: p_cantidad_reposicion IN con DEFAULT 10, p_repuestos OUT
-- Excepciones: -20007 si la cantidad no es positiva
-- Resultado esperado con 02_datos.sql: ver los casos T13 a T15 al final del script
CREATE OR REPLACE PROCEDURE pr_reponer_agotados (
  p_cantidad_reposicion IN  ingrediente.existencia%TYPE DEFAULT 10,
  p_repuestos           OUT PLS_INTEGER
) IS
BEGIN
  IF p_cantidad_reposicion IS NULL OR p_cantidad_reposicion <= 0 THEN
    RAISE_APPLICATION_ERROR(-20007, 'La cantidad de reposición debe ser mayor que cero.');
  END IF;

  p_repuestos := 0;
  FOR r_agotado IN (SELECT i.id_ingrediente, i.nombre, i.unidad
                      FROM ingrediente i
                     WHERE i.existencia <= 0
                     ORDER BY i.id_ingrediente) LOOP
    UPDATE ingrediente
       SET existencia = p_cantidad_reposicion
     WHERE id_ingrediente = r_agotado.id_ingrediente;
    p_repuestos := p_repuestos + 1;
    DBMS_OUTPUT.PUT_LINE('Repuesto: ' || r_agotado.nombre || ' = '
      || p_cantidad_reposicion || ' ' || r_agotado.unidad);
  END LOOP;

  IF p_repuestos = 0 THEN
    DBMS_OUTPUT.PUT_LINE('No hay ingredientes agotados: nada que reponer.');
  END IF;
END pr_reponer_agotados;
/


/* ----------------------------------------------------------------------------
   Invocación de los procedimientos: casos de la matriz de pruebas (sección 11)
   Cada bloque declara su resultado esperado, calculado con 02_datos.sql antes
   de ejecutar, y termina en ROLLBACK.
   -------------------------------------------------------------------------- */

-- T01 · R05 · pr_crear_pedido · notación POSICIONAL · caso ordinario
-- Tablas: mesa, pedido
-- Resultado esperado con 02_datos.sql:
--   Pedido 16 creado en la mesa 3 (RECIBIDO)
--   T01 · id devuelto: 16
DECLARE
  v_id_nuevo pedido.id_pedido%TYPE;
BEGIN
  pr_crear_pedido('QR-MG-03', 'Salsas aparte', v_id_nuevo);
  DBMS_OUTPUT.PUT_LINE('T01 · id devuelto: ' || v_id_nuevo);
  ROLLBACK;
END;
/

-- T02 · R05 · pr_crear_pedido · caso límite: mesa INACTIVA (rama contraria del IF)
-- Tablas: mesa
-- Resultado esperado con 02_datos.sql:
--   T02 · ORA-20001: La mesa 15 está fuera de servicio y no recibe pedidos.
DECLARE
  e_mesa_inactiva EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_mesa_inactiva, -20001);
  v_id_nuevo pedido.id_pedido%TYPE;
BEGIN
  pr_crear_pedido('QR-MG-15', 'Mesa de prueba', v_id_nuevo);
  DBMS_OUTPUT.PUT_LINE('T02 · no debió crear el pedido ' || v_id_nuevo);
  ROLLBACK;
EXCEPTION
  WHEN e_mesa_inactiva THEN
    DBMS_OUTPUT.PUT_LINE('T02 · ' || SQLERRM);
    ROLLBACK;
END;
/

-- T03 · R05 · pr_crear_pedido · notación NOMBRADA, sin p_observacion (usa su DEFAULT)
--       · caso límite: código QR inexistente (NO_DATA_FOUND tratada dentro del procedimiento)
-- Tablas: mesa
-- Resultado esperado con 02_datos.sql:
--   T03 · ORA-20002: El código QR QR-MG-99 no corresponde a ninguna mesa.
DECLARE
  e_qr_inexistente EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_qr_inexistente, -20002);
  v_id_nuevo pedido.id_pedido%TYPE;
BEGIN
  pr_crear_pedido(p_codigo_qr => 'QR-MG-99', p_id_pedido => v_id_nuevo);
  DBMS_OUTPUT.PUT_LINE('T03 · no debió crear el pedido ' || v_id_nuevo);
  ROLLBACK;
EXCEPTION
  WHEN e_qr_inexistente THEN
    DBMS_OUTPUT.PUT_LINE('T03 · ' || SQLERRM);
    ROLLBACK;
END;
/

-- T04 · R07 · pr_agregar_linea · notación NOMBRADA sin p_cantidad (DEFAULT 1) · caso ordinario
-- Tablas: pedido, producto, producto_ingrediente, ingrediente, detalle_pedido
-- Resultado esperado con 02_datos.sql (el pedido 13 tiene 2 líneas y suma 58000):
--   Pedido 13, línea 3: 1 x Chuzo Especial Max Gordo's a 52000 = 52000
--   T04 · pedido 13 ahora suma 110000 en 3 líneas
DECLARE
  v_lineas_pedido PLS_INTEGER;
  v_suma_pedido   NUMBER;
BEGIN
  pr_agregar_linea(p_id_pedido => 13, p_id_producto => 7);
  SELECT COUNT(*), SUM(d.cantidad * d.precio_unitario)
    INTO v_lineas_pedido, v_suma_pedido
    FROM detalle_pedido d
   WHERE d.id_pedido = 13;
  DBMS_OUTPUT.PUT_LINE('T04 · pedido 13 ahora suma ' || v_suma_pedido || ' en ' || v_lineas_pedido || ' líneas');
  ROLLBACK;
END;
/

-- T05 · R07 · pr_agregar_linea · caso límite: plato con ingrediente agotado
--       (dispara e_producto_agotado, declarada y tratada dentro del procedimiento)
-- Tablas: pedido, producto, producto_ingrediente, ingrediente, detalle_pedido
-- Resultado esperado con 02_datos.sql (Chuzo MaxPorky lleva bondiola de cerdo, existencia 0):
--   Rechazado: Chuzo MaxPorky no se puede pedir (no disponible o con ingrediente agotado). El pedido 13 no cambia.
--   T05 · el pedido 13 sigue con 2 líneas
DECLARE
  v_lineas_pedido PLS_INTEGER;
BEGIN
  pr_agregar_linea(13, 9, 2);
  SELECT COUNT(*) INTO v_lineas_pedido FROM detalle_pedido d WHERE d.id_pedido = 13;
  DBMS_OUTPUT.PUT_LINE('T05 · el pedido 13 sigue con ' || v_lineas_pedido || ' líneas');
  ROLLBACK;
END;
/

-- T06 · R07 · pr_agregar_linea · caso límite: pedido que ya fue ENTREGADO
-- Tablas: pedido
-- Resultado esperado con 02_datos.sql:
--   T06 · ORA-20006: El pedido 9 está ENTREGADO: solo se agregan platos a pedidos RECIBIDO.
DECLARE
  e_pedido_cerrado EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_pedido_cerrado, -20006);
BEGIN
  pr_agregar_linea(9, 5);
  ROLLBACK;
EXCEPTION
  WHEN e_pedido_cerrado THEN
    DBMS_OUTPUT.PUT_LINE('T06 · ' || SQLERRM);
    ROLLBACK;
END;
/

-- T07 · R07 · pr_agregar_linea · caso límite: producto inexistente
-- Tablas: pedido, producto
-- Resultado esperado con 02_datos.sql:
--   T07 · ORA-20008: El producto 999 no existe en el menú.
DECLARE
  e_producto_inexistente EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_producto_inexistente, -20008);
BEGIN
  pr_agregar_linea(p_id_pedido => 13, p_id_producto => 999, p_cantidad => 1);
  ROLLBACK;
EXCEPTION
  WHEN e_producto_inexistente THEN
    DBMS_OUTPUT.PUT_LINE('T07 · ' || SQLERRM);
    ROLLBACK;
END;
/

-- T08 · R06 · pr_avanzar_estado · notación NOMBRADA, parámetro IN OUT · caso ordinario
-- Tablas: pedido
-- Resultado esperado con 02_datos.sql:
--   Pedido 13: RECIBIDO -> EN_PREPARACION
--   T08 · p_estado devuelto: EN_PREPARACION
DECLARE
  v_estado_destino pedido.estado%TYPE := 'EN_PREPARACION';
BEGIN
  pr_avanzar_estado(p_id_pedido => 13, p_estado => v_estado_destino);
  DBMS_OUTPUT.PUT_LINE('T08 · p_estado devuelto: ' || v_estado_destino);
  ROLLBACK;
END;
/

-- T09 · R06 · pr_avanzar_estado · notación POSICIONAL, cobro con método de pago · caso ordinario
-- Tablas: pedido
-- Resultado esperado con 02_datos.sql:
--   Pedido 9: ENTREGADO -> PAGADO
--   T09 · p_estado devuelto: PAGADO · método guardado: NEQUI
DECLARE
  v_estado_destino pedido.estado%TYPE := 'PAGADO';
  v_metodo_guardado pedido.metodo_pago%TYPE;
BEGIN
  pr_avanzar_estado(9, v_estado_destino, 'Nequi');
  SELECT ped.metodo_pago INTO v_metodo_guardado FROM pedido ped WHERE ped.id_pedido = 9;
  DBMS_OUTPUT.PUT_LINE('T09 · p_estado devuelto: ' || v_estado_destino || ' · método guardado: ' || v_metodo_guardado);
  ROLLBACK;
END;
/

-- T10 · R06 · pr_avanzar_estado · caso límite: cancelar un pedido ya PAGADO (rama ELSE del CASE)
-- Tablas: pedido
-- Resultado esperado con 02_datos.sql:
--   T10 · ORA-20003: El pedido 1 está PAGADO y no puede pasar a CANCELADO.
DECLARE
  e_cambio_no_permitido EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cambio_no_permitido, -20003);
  v_estado_destino pedido.estado%TYPE := 'CANCELADO';
BEGIN
  pr_avanzar_estado(1, v_estado_destino);
  ROLLBACK;
EXCEPTION
  WHEN e_cambio_no_permitido THEN
    DBMS_OUTPUT.PUT_LINE('T10 · ' || SQLERRM);
    ROLLBACK;
END;
/

-- T11 · R06 · pr_avanzar_estado · caso límite: cobrar sin método de pago (valor nulo por DEFAULT)
-- Tablas: pedido
-- Resultado esperado con 02_datos.sql:
--   T11 · ORA-20004: Para cobrar el pedido 10 indique el método de pago.
DECLARE
  e_falta_metodo EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_falta_metodo, -20004);
  v_estado_destino pedido.estado%TYPE := 'PAGADO';
BEGIN
  pr_avanzar_estado(p_id_pedido => 10, p_estado => v_estado_destino);
  ROLLBACK;
EXCEPTION
  WHEN e_falta_metodo THEN
    DBMS_OUTPUT.PUT_LINE('T11 · ' || SQLERRM);
    ROLLBACK;
END;
/

-- T12 · R06 · pr_avanzar_estado · caso límite: pedido inexistente
-- Tablas: pedido
-- Resultado esperado con 02_datos.sql:
--   T12 · ORA-20005: El pedido 99 no existe.
DECLARE
  e_pedido_inexistente EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_pedido_inexistente, -20005);
  v_estado_destino pedido.estado%TYPE := 'EN_PREPARACION';
BEGIN
  pr_avanzar_estado(99, v_estado_destino);
  ROLLBACK;
EXCEPTION
  WHEN e_pedido_inexistente THEN
    DBMS_OUTPUT.PUT_LINE('T12 · ' || SQLERRM);
    ROLLBACK;
END;
/

-- T13 y T14 · R08 · pr_reponer_agotados · notación NOMBRADA sin la cantidad (DEFAULT 10), parámetro OUT
--   T13 caso ordinario: hay un ingrediente agotado
--   T14 caso límite: segunda llamada, ya no quedan agotados (conjunto vacío)
-- Tablas: ingrediente
-- Resultado esperado con 02_datos.sql:
--   Repuesto: Bondiola de cerdo = 10 KG
--   T13 · ingredientes repuestos: 1
--   No hay ingredientes agotados: nada que reponer.
--   T14 · ingredientes repuestos: 0
DECLARE
  v_cuantos_repuestos PLS_INTEGER;
BEGIN
  pr_reponer_agotados(p_repuestos => v_cuantos_repuestos);
  DBMS_OUTPUT.PUT_LINE('T13 · ingredientes repuestos: ' || v_cuantos_repuestos);
  pr_reponer_agotados(p_repuestos => v_cuantos_repuestos);
  DBMS_OUTPUT.PUT_LINE('T14 · ingredientes repuestos: ' || v_cuantos_repuestos);
  ROLLBACK;
END;
/

-- T15 · R08 · pr_reponer_agotados · caso límite: cantidad de reposición en 0
-- Tablas: ingrediente
-- Resultado esperado con 02_datos.sql:
--   T15 · ORA-20007: La cantidad de reposición debe ser mayor que cero.
DECLARE
  e_cantidad_invalida EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cantidad_invalida, -20007);
  v_cuantos_repuestos PLS_INTEGER;
BEGIN
  pr_reponer_agotados(0, v_cuantos_repuestos);
  ROLLBACK;
EXCEPTION
  WHEN e_cantidad_invalida THEN
    DBMS_OUTPUT.PUT_LINE('T15 · ' || SQLERRM);
    ROLLBACK;
END;
/
