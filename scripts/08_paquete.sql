/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 08_paquete.sql · Entrega E3
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: paquete pkg_qrfoodie (especificación y cuerpo) con las reglas del pedido
   ========================================================================== */

-- El paquete reúne lo que usa la pantalla de la mesa (QR) para armar un pedido:
-- el total (R01), si un plato se puede pedir (R02) y agregar platos al pedido (R07),
-- con el límite de cantidad por línea (R03) como constante pública.
-- Errores propios del paquete (RAISE_APPLICATION_ERROR):
--   -20010 el pedido no existe              -20013 cantidad fuera de 1..c_max_cantidad_linea
--   -20011 el pedido ya no está RECIBIDO    -20014 el plato no se puede pedir (R02)
--   -20012 el producto no existe en el menú
-- Ningún subprograma hace COMMIT: confirma quien lo llama.
-- Las pruebas del paquete están en 10_pruebas.sql (T01, T02 y T03).


/* ----------------------------------------------------------------------------
   Especificación: lo que ven los demás programas
   -------------------------------------------------------------------------- */
CREATE OR REPLACE PACKAGE pkg_qrfoodie IS

  -- R03 · Cada línea lleva entre 1 y 20 unidades (el mismo límite del CHECK de detalle_pedido)
  c_max_cantidad_linea CONSTANT PLS_INTEGER := 20;

  -- R01 · El total de un pedido es la suma de cantidad × precio_unitario de sus líneas
  -- Tablas: pedido, detalle_pedido (leen)
  -- Devuelve el total; 0 si el pedido no tiene líneas; NULL si el pedido no existe
  -- Resultado esperado con 02_datos.sql: total_pedido(5) = 750000; total_pedido(99) = NULL
  FUNCTION total_pedido (
    p_id_pedido IN pedido.id_pedido%TYPE
  ) RETURN NUMBER;

  -- R02 · Un plato se puede pedir solo si está disponible y ninguno de sus ingredientes está agotado
  -- Tablas: producto, producto_ingrediente, ingrediente (leen)
  -- Devuelve 'S' o 'N' ('N' también si el producto no existe)
  -- Resultado esperado con 02_datos.sql: se_puede_pedir(7) = 'S'; se_puede_pedir(9) = 'N'
  FUNCTION se_puede_pedir (
    p_id_producto IN producto.id_producto%TYPE
  ) RETURN VARCHAR2;

  -- R07 · Una línea solo se agrega a un pedido RECIBIDO, con el precio vigente del menú,
  --       con un plato que se puede pedir (R02) y entre 1 y c_max_cantidad_linea unidades (R03)
  -- Versión 1 (sobrecarga): el plato se indica por su código
  -- Tablas: pedido, producto, producto_ingrediente, ingrediente (leen), detalle_pedido (inserta)
  -- Resultado esperado con 02_datos.sql: agregar_linea(13, 7) agrega la línea 3 del pedido 13,
  --   1 x Chuzo Especial Max Gordo's a 52000; el pedido 13 queda en 110000
  PROCEDURE agregar_linea (
    p_id_pedido   IN pedido.id_pedido%TYPE,
    p_id_producto IN producto.id_producto%TYPE,
    p_cantidad    IN detalle_pedido.cantidad%TYPE DEFAULT 1
  );

  -- R07 · Versión 2 (sobrecarga): el plato se indica por su nombre, como lo ve el cliente en el menú
  -- Tablas: producto (lee) y las de la versión 1
  -- Resultado esperado con 02_datos.sql: agregar_linea(13, 'Sweet Bacon', 2) agrega
  --   2 x Sweet Bacon a 42000 = 84000; agregar_linea(13, 'Bandeja Paisa') da ORA-20012
  PROCEDURE agregar_linea (
    p_id_pedido       IN pedido.id_pedido%TYPE,
    p_nombre_producto IN producto.nombre%TYPE,
    p_cantidad        IN detalle_pedido.cantidad%TYPE DEFAULT 1
  );

  -- R07 · Importe de las líneas agregadas con el paquete en esta sesión (caja o mesa)
  -- Tablas: ninguna; lee la variable de estado privada g_importe_sesion
  -- Resultado esperado: 0 recién reiniciado; acumula el importe de cada línea agregada
  FUNCTION importe_sesion RETURN NUMBER;

  -- R07 · Pone en cero el acumulado de la sesión (al abrir caja o al empezar una prueba)
  -- Tablas: ninguna; cambia g_importe_sesion y g_lineas_sesion
  -- Resultado esperado: importe_sesion = 0 después de llamarlo
  PROCEDURE reiniciar_sesion;

END pkg_qrfoodie;
/


/* ----------------------------------------------------------------------------
   Cuerpo: la implementación y lo privado
   -------------------------------------------------------------------------- */
CREATE OR REPLACE PACKAGE BODY pkg_qrfoodie IS

  -- Variables de estado privadas: viven mientras dure la sesión y cambian entre llamadas.
  -- Solo el cuerpo las ve; fuera del paquete se leen con importe_sesion.
  g_importe_sesion NUMBER      := 0;
  g_lineas_sesion  PLS_INTEGER := 0;


  -- R07 · Privado · Valida que el pedido exista y siga RECIBIDO antes de tocar sus líneas
  -- Tablas: pedido (lee)
  -- Excepciones: -20010 si el pedido no existe (NO_DATA_FOUND); -20011 si no está RECIBIDO
  -- Resultado esperado con 02_datos.sql: pedido 13 pasa; pedido 9 (ENTREGADO) da -20011
  PROCEDURE validar_pedido_abierto (
    p_id_pedido IN pedido.id_pedido%TYPE
  ) IS
    v_estado_pedido pedido.estado%TYPE;
  BEGIN
    SELECT ped.estado
      INTO v_estado_pedido
      FROM pedido ped
     WHERE ped.id_pedido = p_id_pedido;

    IF v_estado_pedido <> 'RECIBIDO' THEN
      RAISE_APPLICATION_ERROR(-20011,
        'El pedido ' || p_id_pedido || ' está ' || v_estado_pedido
        || ': solo se agregan platos a pedidos RECIBIDO.');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20010, 'El pedido ' || p_id_pedido || ' no existe.');
  END validar_pedido_abierto;


  -- R01 · Ver la especificación
  FUNCTION total_pedido (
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
  END total_pedido;


  -- R02 · Ver la especificación
  FUNCTION se_puede_pedir (
    p_id_producto IN producto.id_producto%TYPE
  ) RETURN VARCHAR2 IS
    v_disponible_hoy producto.disponible%TYPE;
    v_agotados       PLS_INTEGER;
  BEGIN
    SELECT pr.disponible
      INTO v_disponible_hoy
      FROM producto pr
     WHERE pr.id_producto = p_id_producto;

    SELECT COUNT(*)
      INTO v_agotados
      FROM producto_ingrediente pi
      JOIN ingrediente i ON i.id_ingrediente = pi.id_ingrediente
     WHERE pi.id_producto = p_id_producto
       AND i.existencia <= 0;

    IF v_disponible_hoy = 'S' AND v_agotados = 0 THEN
      RETURN 'S';
    ELSE
      RETURN 'N';
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 'N';
  END se_puede_pedir;


  -- R07 · Versión 1 · Ver la especificación
  -- Excepciones: -20010 y -20011 (desde validar_pedido_abierto), -20012, -20013 y -20014
  PROCEDURE agregar_linea (
    p_id_pedido   IN pedido.id_pedido%TYPE,
    p_id_producto IN producto.id_producto%TYPE,
    p_cantidad    IN detalle_pedido.cantidad%TYPE DEFAULT 1
  ) IS
    v_nombre_plato   producto.nombre%TYPE;
    v_precio_vigente producto.precio%TYPE;
    v_nueva_linea    detalle_pedido.linea%TYPE;
  BEGIN
    validar_pedido_abierto(p_id_pedido);

    IF p_cantidad IS NULL OR p_cantidad < 1 OR p_cantidad > c_max_cantidad_linea THEN
      RAISE_APPLICATION_ERROR(-20013,
        'La cantidad debe estar entre 1 y ' || c_max_cantidad_linea
        || '; se recibió ' || NVL(TO_CHAR(p_cantidad), '(vacío)') || '.');
    END IF;

    BEGIN
      SELECT pr.nombre, pr.precio
        INTO v_nombre_plato, v_precio_vigente
        FROM producto pr
       WHERE pr.id_producto = p_id_producto;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20012, 'El producto ' || p_id_producto || ' no existe en el menú.');
    END;

    IF se_puede_pedir(p_id_producto) = 'N' THEN
      RAISE_APPLICATION_ERROR(-20014,
        v_nombre_plato || ' no se puede pedir: no está disponible o tiene un ingrediente agotado.');
    END IF;

    SELECT NVL(MAX(d.linea), 0) + 1
      INTO v_nueva_linea
      FROM detalle_pedido d
     WHERE d.id_pedido = p_id_pedido;

    INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario)
    VALUES (p_id_pedido, v_nueva_linea, p_id_producto, p_cantidad, v_precio_vigente);

    g_importe_sesion := g_importe_sesion + p_cantidad * v_precio_vigente;
    g_lineas_sesion  := g_lineas_sesion + 1;

    DBMS_OUTPUT.PUT_LINE('Pedido ' || p_id_pedido || ', línea ' || v_nueva_linea || ': '
      || p_cantidad || ' x ' || v_nombre_plato || ' a ' || v_precio_vigente
      || ' = ' || (p_cantidad * v_precio_vigente)
      || ' · acumulado de la sesión: ' || g_importe_sesion
      || ' en ' || g_lineas_sesion || ' línea(s)');
  END agregar_linea;


  -- R07 · Versión 2 · Ver la especificación
  -- Excepciones: -20012 si el nombre no está en el menú; las demás vienen de la versión 1
  PROCEDURE agregar_linea (
    p_id_pedido       IN pedido.id_pedido%TYPE,
    p_nombre_producto IN producto.nombre%TYPE,
    p_cantidad        IN detalle_pedido.cantidad%TYPE DEFAULT 1
  ) IS
    v_id_plato producto.id_producto%TYPE;
  BEGIN
    BEGIN
      SELECT pr.id_producto
        INTO v_id_plato
        FROM producto pr
       WHERE UPPER(pr.nombre) = UPPER(TRIM(p_nombre_producto));
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20012,
          'El producto ' || p_nombre_producto || ' no existe en el menú.');
    END;

    agregar_linea(p_id_pedido   => p_id_pedido,
                  p_id_producto => v_id_plato,
                  p_cantidad    => p_cantidad);
  END agregar_linea;


  -- R07 · Ver la especificación
  FUNCTION importe_sesion RETURN NUMBER IS
  BEGIN
    RETURN g_importe_sesion;
  END importe_sesion;


  -- R07 · Ver la especificación
  PROCEDURE reiniciar_sesion IS
  BEGIN
    g_importe_sesion := 0;
    g_lineas_sesion  := 0;
  END reiniciar_sesion;

END pkg_qrfoodie;
/
