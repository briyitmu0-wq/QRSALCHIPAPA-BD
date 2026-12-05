/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 10_pruebas.sql · Entrega E3
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: casos T01 a T06 del paquete y de los disparadores, y verificaciones V1 a V8 (y V3)
   ========================================================================== */

-- Se ejecuta UNA vez, en la misma sesión (un solo script en SQL Scripts), justo después
-- de 00 a 09. Los resultados esperados se calcularon con 02_datos.sql antes de ejecutar.
-- T01 a T03 (paquete) terminan en ROLLBACK: los datos siguen iguales a 02_datos.sql.
-- T04 a T06 (disparadores) terminan en COMMIT para que la auditoría quede consultable
-- (E4) y se pueda mostrar en la sustentación. Para repetir: ejecutar otra vez 00 a 10.
-- Los ORA-20xxx que aparecen en la salida son los casos límite: cada bloque los atrapa
-- con PRAGMA EXCEPTION_INIT y los imprime. El único error sin atrapar es el de V3, al
-- final, que es el resultado esperado de esa verificación.

SET SERVEROUTPUT ON;

-- Condición 4 del enunciado: usuario y hora de Colombia al empezar la ejecución
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' AS hora_colombia FROM dual;


/* ----------------------------------------------------------------------------
   Paquete pkg_qrfoodie (08_paquete.sql)
   -------------------------------------------------------------------------- */

-- T01 · cada subprograma público, caso ordinario
-- R01, R02, R03 y R07 · Tablas: pedido, detalle_pedido, producto, producto_ingrediente, ingrediente
-- agregar_linea versión 1 con notación posicional y cantidad por DEFAULT;
-- versión 2 con notación nombrada
-- Resultado esperado con 02_datos.sql:
--   T01 · c_max_cantidad_linea = 20
--   T01 · total_pedido(5) = 750000
--   T01 · se_puede_pedir(7) = S
--   Pedido 13, línea 3: 1 x Chuzo Especial Max Gordo's a 52000 = 52000 · acumulado de la sesión: 52000 en 1 línea(s)
--   Pedido 13, línea 4: 2 x Sweet Bacon a 42000 = 84000 · acumulado de la sesión: 136000 en 2 línea(s)
--   T01 · pedido 13 ahora suma 194000 en 4 líneas
--   T01 · importe_sesion = 136000
DECLARE
  v_lineas_pedido PLS_INTEGER;
BEGIN
  pkg_qrfoodie.reiniciar_sesion;
  DBMS_OUTPUT.PUT_LINE('T01 · c_max_cantidad_linea = ' || pkg_qrfoodie.c_max_cantidad_linea);
  DBMS_OUTPUT.PUT_LINE('T01 · total_pedido(5) = ' || pkg_qrfoodie.total_pedido(5));
  DBMS_OUTPUT.PUT_LINE('T01 · se_puede_pedir(7) = ' || pkg_qrfoodie.se_puede_pedir(7));

  pkg_qrfoodie.agregar_linea(13, 7);
  pkg_qrfoodie.agregar_linea(p_id_pedido       => 13,
                             p_nombre_producto => 'Sweet Bacon',
                             p_cantidad        => 2);

  SELECT COUNT(*)
    INTO v_lineas_pedido
    FROM detalle_pedido d
   WHERE d.id_pedido = 13;
  DBMS_OUTPUT.PUT_LINE('T01 · pedido 13 ahora suma ' || pkg_qrfoodie.total_pedido(13)
    || ' en ' || v_lineas_pedido || ' líneas');
  DBMS_OUTPUT.PUT_LINE('T01 · importe_sesion = ' || pkg_qrfoodie.importe_sesion);
  ROLLBACK;
END;
/

-- T02 · cada subprograma público, caso límite: dato inexistente, conjunto vacío, frontera
-- R01, R02, R03 y R07 · Tablas: las de T01
-- Resultado esperado con 02_datos.sql:
--   T02 · importe_sesion recién reiniciado = 0
--   T02 · total_pedido(99) = NULL
--   T02 · se_puede_pedir(9) = N
--   T02 · ORA-20010: El pedido 99 no existe.
--   T02 · ORA-20011: El pedido 9 está ENTREGADO: solo se agregan platos a pedidos RECIBIDO.
--   T02 · ORA-20012: El producto Bandeja Paisa no existe en el menú.
--   T02 · ORA-20013: La cantidad debe estar entre 1 y 20; se recibió 21.
--   T02 · ORA-20014: Chuzo MaxPorky no se puede pedir: no está disponible o tiene un ingrediente agotado.
--   Pedido 13, línea 3: 20 x Chuzo Especial Max Gordo's a 52000 = 1040000 · acumulado de la sesión: 1040000 en 1 línea(s)
--   T02 · frontera: 20 unidades sí se aceptan; importe_sesion = 1040000
DECLARE
  e_pedido_inexistente   EXCEPTION;
  e_pedido_cerrado       EXCEPTION;
  e_producto_inexistente EXCEPTION;
  e_cantidad_fuera       EXCEPTION;
  e_plato_agotado        EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_pedido_inexistente,   -20010);
  PRAGMA EXCEPTION_INIT(e_pedido_cerrado,       -20011);
  PRAGMA EXCEPTION_INIT(e_producto_inexistente, -20012);
  PRAGMA EXCEPTION_INIT(e_cantidad_fuera,       -20013);
  PRAGMA EXCEPTION_INIT(e_plato_agotado,        -20014);
BEGIN
  pkg_qrfoodie.reiniciar_sesion;
  DBMS_OUTPUT.PUT_LINE('T02 · importe_sesion recién reiniciado = ' || pkg_qrfoodie.importe_sesion);
  DBMS_OUTPUT.PUT_LINE('T02 · total_pedido(99) = '
    || NVL(TO_CHAR(pkg_qrfoodie.total_pedido(99)), 'NULL'));
  DBMS_OUTPUT.PUT_LINE('T02 · se_puede_pedir(9) = ' || pkg_qrfoodie.se_puede_pedir(9));

  BEGIN
    pkg_qrfoodie.agregar_linea(99, 7);
  EXCEPTION
    WHEN e_pedido_inexistente THEN DBMS_OUTPUT.PUT_LINE('T02 · ' || SQLERRM);
  END;

  BEGIN
    pkg_qrfoodie.agregar_linea(9, 7);
  EXCEPTION
    WHEN e_pedido_cerrado THEN DBMS_OUTPUT.PUT_LINE('T02 · ' || SQLERRM);
  END;

  BEGIN
    pkg_qrfoodie.agregar_linea(13, 'Bandeja Paisa');
  EXCEPTION
    WHEN e_producto_inexistente THEN DBMS_OUTPUT.PUT_LINE('T02 · ' || SQLERRM);
  END;

  BEGIN
    pkg_qrfoodie.agregar_linea(13, 7, pkg_qrfoodie.c_max_cantidad_linea + 1);
  EXCEPTION
    WHEN e_cantidad_fuera THEN DBMS_OUTPUT.PUT_LINE('T02 · ' || SQLERRM);
  END;

  BEGIN
    pkg_qrfoodie.agregar_linea(13, 9);
  EXCEPTION
    WHEN e_plato_agotado THEN DBMS_OUTPUT.PUT_LINE('T02 · ' || SQLERRM);
  END;

  pkg_qrfoodie.agregar_linea(13, 7, pkg_qrfoodie.c_max_cantidad_linea);
  DBMS_OUTPUT.PUT_LINE('T02 · frontera: 20 unidades sí se aceptan; importe_sesion = '
    || pkg_qrfoodie.importe_sesion);
  ROLLBACK;
END;
/

-- T03 · dos llamadas seguidas al subprograma que usa la variable de estado (V4)
-- R07 · Tablas: pedido, producto, detalle_pedido · Variable: g_importe_sesion
-- Son dos bloques distintos y el primero termina en ROLLBACK: la segunda llamada parte
-- del valor que dejó la primera, porque el estado del paquete vive en la sesión y el
-- ROLLBACK no lo devuelve.
-- Resultado esperado con 02_datos.sql:
--   T03 · al empezar: importe_sesion = 0
--   Pedido 14, línea 2: 1 x Papa-Com Especial a 50000 = 50000 · acumulado de la sesión: 50000 en 1 línea(s)
--   T03 · primera llamada: importe_sesion = 50000
--   Pedido 14, línea 2: 2 x Hamburguesa Gourmet a 38000 = 76000 · acumulado de la sesión: 126000 en 2 línea(s)
--   T03 · segunda llamada: importe_sesion = 126000 (50000 + 76000)
BEGIN
  pkg_qrfoodie.reiniciar_sesion;
  DBMS_OUTPUT.PUT_LINE('T03 · al empezar: importe_sesion = ' || pkg_qrfoodie.importe_sesion);
  pkg_qrfoodie.agregar_linea(14, 1);
  DBMS_OUTPUT.PUT_LINE('T03 · primera llamada: importe_sesion = ' || pkg_qrfoodie.importe_sesion);
  ROLLBACK;
END;
/

BEGIN
  pkg_qrfoodie.agregar_linea(14, 'Hamburguesa Gourmet', 2);
  DBMS_OUTPUT.PUT_LINE('T03 · segunda llamada: importe_sesion = ' || pkg_qrfoodie.importe_sesion
    || ' (50000 + 76000)');
  ROLLBACK;
END;
/


/* ----------------------------------------------------------------------------
   Disparadores de pedido (09_disparadores.sql)
   -------------------------------------------------------------------------- */

-- T04 · sentencia que cumple la regla de trg_pedido_validar (V5)
-- R06 y R11 · Tablas: pedido, auditoria
-- ENTREGADO -> PAGADO está permitido. metodo_pago llega como '  nequi ' y el disparador
-- lo guarda como 'NEQUI' (mantenimiento); sin eso el CHECK de metodo_pago lo rechazaría.
-- Resultado esperado con 02_datos.sql:
--   T04 · auditoría antes: 0
--   T04 · filas actualizadas: 1
--   T04 · pedido 9: estado PAGADO, metodo_pago NEQUI
--   T04 · auditoría después: 1 (1 fila nueva por 1 fila afectada)
DECLARE
  v_auditoria_antes   PLS_INTEGER;
  v_auditoria_despues PLS_INTEGER;
  v_filas_afectadas   PLS_INTEGER;
  v_estado_guardado   pedido.estado%TYPE;
  v_metodo_guardado   pedido.metodo_pago%TYPE;
BEGIN
  SELECT COUNT(*) INTO v_auditoria_antes FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T04 · auditoría antes: ' || v_auditoria_antes);

  UPDATE pedido
     SET estado      = 'PAGADO',
         metodo_pago = '  nequi '
   WHERE id_pedido = 9;
  v_filas_afectadas := SQL%ROWCOUNT;
  DBMS_OUTPUT.PUT_LINE('T04 · filas actualizadas: ' || v_filas_afectadas);

  SELECT ped.estado, ped.metodo_pago
    INTO v_estado_guardado, v_metodo_guardado
    FROM pedido ped
   WHERE ped.id_pedido = 9;
  DBMS_OUTPUT.PUT_LINE('T04 · pedido 9: estado ' || v_estado_guardado
    || ', metodo_pago ' || v_metodo_guardado);

  SELECT COUNT(*) INTO v_auditoria_despues FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T04 · auditoría después: ' || v_auditoria_despues || ' ('
    || (v_auditoria_despues - v_auditoria_antes) || ' fila nueva por '
    || v_filas_afectadas || ' fila afectada)');
END;
/

-- T05 · caso límite que viola la regla de trg_pedido_validar (V6)
-- R06, R05 y R11 · Tablas: pedido, mesa, auditoria
-- La sentencia toca dos filas: el pedido 13 (RECIBIDO -> CANCELADO, permitido) y el
-- pedido 1 (PAGADO -> CANCELADO, no permitido). Al fallar una fila se deshace toda la
-- sentencia: el pedido 13 tampoco cambia y la auditoría no gana filas.
-- Resultado esperado con 02_datos.sql:
--   T05 · auditoría antes: 1
--   T05 · ORA-20020: El pedido 1 está PAGADO y no puede pasar a CANCELADO.
--         ORA-06512: en "<ESQUEMA>.TRG_PEDIDO_VALIDAR", línea ...
--         ORA-04088: error durante la ejecución del disparador '<ESQUEMA>.TRG_PEDIDO_VALIDAR'
--         (el texto de ORA-06512 y ORA-04088 lo pone Oracle en el idioma de la sesión)
--   T05 · pedido 1 sigue PAGADO; pedido 13 sigue RECIBIDO
--   T05 · ORA-20021: La mesa 15 está fuera de servicio y no recibe pedidos.
--   T05 · pedidos en la mesa 15: 0
--   T05 · auditoría después: 1 (sin filas nuevas)
DECLARE
  e_cambio_no_permitido EXCEPTION;
  e_mesa_inactiva       EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cambio_no_permitido, -20020);
  PRAGMA EXCEPTION_INIT(e_mesa_inactiva,       -20021);
  v_auditoria_antes   PLS_INTEGER;
  v_auditoria_despues PLS_INTEGER;
  v_estado_uno        pedido.estado%TYPE;
  v_estado_trece      pedido.estado%TYPE;
  v_pedidos_mesa_15   PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_auditoria_antes FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T05 · auditoría antes: ' || v_auditoria_antes);

  BEGIN
    UPDATE pedido
       SET estado = 'CANCELADO'
     WHERE id_pedido IN (13, 1);
  EXCEPTION
    WHEN e_cambio_no_permitido THEN
      DBMS_OUTPUT.PUT_LINE('T05 · ' || DBMS_UTILITY.FORMAT_ERROR_STACK);
  END;

  SELECT ped.estado INTO v_estado_uno   FROM pedido ped WHERE ped.id_pedido = 1;
  SELECT ped.estado INTO v_estado_trece FROM pedido ped WHERE ped.id_pedido = 13;
  DBMS_OUTPUT.PUT_LINE('T05 · pedido 1 sigue ' || v_estado_uno
    || '; pedido 13 sigue ' || v_estado_trece);

  BEGIN
    INSERT INTO pedido (id_pedido, id_mesa, observacion)
    VALUES (17, 15, 'Pedido de prueba');
  EXCEPTION
    WHEN e_mesa_inactiva THEN
      DBMS_OUTPUT.PUT_LINE('T05 · ' || SQLERRM);
  END;

  SELECT COUNT(*) INTO v_pedidos_mesa_15 FROM pedido ped WHERE ped.id_mesa = 15;
  DBMS_OUTPUT.PUT_LINE('T05 · pedidos en la mesa 15: ' || v_pedidos_mesa_15);

  SELECT COUNT(*) INTO v_auditoria_despues FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T05 · auditoría después: ' || v_auditoria_despues || ' ('
    || CASE WHEN v_auditoria_despues = v_auditoria_antes THEN 'sin filas nuevas'
            ELSE (v_auditoria_despues - v_auditoria_antes) || ' filas nuevas' END || ')');
END;
/

-- T06 · INSERT de 1 fila, UPDATE de varias filas y DELETE de 1 fila sobre pedido (V7)
-- R11 · Tablas: pedido, auditoria
-- El INSERT no trae fecha_hora ni estado: el disparador completa fecha_hora y el DEFAULT
-- pone RECIBIDO; la observación llega con espacios y se guarda recortada.
-- El UPDATE toca los pedidos RECIBIDO: 13, 14, 15 y el nuevo 16 (n = 4).
-- Resultado esperado con 02_datos.sql:
--   T06 · auditoría antes: 1
--   T06 · INSERT: 1 fila · pedido 16 RECIBIDO, observacion 'Sin hielo', fecha_hora completada: S
--   T06 · auditoría tras el INSERT: 2 (1 nueva)
--   T06 · UPDATE: 4 filas
--   T06 · auditoría tras el UPDATE: 6 (4 nuevas)
--   T06 · DELETE: 1 fila
--   T06 · auditoría tras el DELETE: 7 (1 nueva)
--   T06 · filas nuevas en T06: 6 = 1 + 4 + 1
--   T06 · fila del DELETE: datos_antes lleno = S, datos_despues NULL = S
DECLARE
  v_auditoria_inicio  PLS_INTEGER;
  v_auditoria_paso    PLS_INTEGER;
  v_auditoria_previa  PLS_INTEGER;
  v_estado_nuevo      pedido.estado%TYPE;
  v_observacion_nueva pedido.observacion%TYPE;
  v_fecha_completada  CHAR(1);
  v_antes_lleno       CHAR(1);
  v_despues_vacio     CHAR(1);
  v_filas_afectadas   PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_auditoria_inicio FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T06 · auditoría antes: ' || v_auditoria_inicio);
  v_auditoria_previa := v_auditoria_inicio;

  INSERT INTO pedido (id_pedido, id_mesa, observacion)
  VALUES (16, 3, '  Sin hielo  ');
  v_filas_afectadas := SQL%ROWCOUNT;
  SELECT ped.estado, ped.observacion, CASE WHEN ped.fecha_hora IS NOT NULL THEN 'S' ELSE 'N' END
    INTO v_estado_nuevo, v_observacion_nueva, v_fecha_completada
    FROM pedido ped
   WHERE ped.id_pedido = 16;
  DBMS_OUTPUT.PUT_LINE('T06 · INSERT: ' || v_filas_afectadas || ' fila · pedido 16 ' || v_estado_nuevo
    || ', observacion ''' || v_observacion_nueva || ''', fecha_hora completada: ' || v_fecha_completada);
  SELECT COUNT(*) INTO v_auditoria_paso FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T06 · auditoría tras el INSERT: ' || v_auditoria_paso
    || ' (' || (v_auditoria_paso - v_auditoria_previa) || ' nueva)');
  v_auditoria_previa := v_auditoria_paso;

  UPDATE pedido
     SET observacion = 'Cliente esperando'
   WHERE estado = 'RECIBIDO';
  DBMS_OUTPUT.PUT_LINE('T06 · UPDATE: ' || SQL%ROWCOUNT || ' filas');
  SELECT COUNT(*) INTO v_auditoria_paso FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T06 · auditoría tras el UPDATE: ' || v_auditoria_paso
    || ' (' || (v_auditoria_paso - v_auditoria_previa) || ' nuevas)');
  v_auditoria_previa := v_auditoria_paso;

  DELETE FROM pedido
   WHERE id_pedido = 16;
  DBMS_OUTPUT.PUT_LINE('T06 · DELETE: ' || SQL%ROWCOUNT || ' fila');
  SELECT COUNT(*) INTO v_auditoria_paso FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('T06 · auditoría tras el DELETE: ' || v_auditoria_paso
    || ' (' || (v_auditoria_paso - v_auditoria_previa) || ' nueva)');
  DBMS_OUTPUT.PUT_LINE('T06 · filas nuevas en T06: ' || (v_auditoria_paso - v_auditoria_inicio)
    || ' = 1 + 4 + 1');

  SELECT CASE WHEN aud.datos_antes   IS NOT NULL THEN 'S' ELSE 'N' END,
         CASE WHEN aud.datos_despues IS NULL     THEN 'S' ELSE 'N' END
    INTO v_antes_lleno, v_despues_vacio
    FROM auditoria aud
   WHERE aud.operacion = 'DELETE'
     AND aud.clave = '16';
  DBMS_OUTPUT.PUT_LINE('T06 · fila del DELETE: datos_antes lleno = ' || v_antes_lleno
    || ', datos_despues NULL = ' || v_despues_vacio);
END;
/

-- T04 a T06 quedan confirmados para consultar la auditoría (E4) y mostrarla en vivo
COMMIT;

-- E4 · auditoría después de T04 a T06
-- Resultado esperado con 02_datos.sql: 7 filas
--   1 UPDATE 9  antes  mesa=6; estado=ENTREGADO; metodo_pago=; observacion=
--               después mesa=6; estado=PAGADO; metodo_pago=NEQUI; observacion=
--   2 INSERT 16 antes  NULL
--               después mesa=3; estado=RECIBIDO; metodo_pago=; observacion=Sin hielo
--   3 a 6 UPDATE 13, 14, 15 y 16 (en cualquier orden): observacion pasa a Cliente esperando
--               (13 en la mesa 11, 14 en la 12, 15 en la 14, 16 en la 3; el 16 antes decía Sin hielo)
--   7 DELETE 16 antes  mesa=3; estado=RECIBIDO; metodo_pago=; observacion=Cliente esperando
--               después NULL
--   usuario = el del workspace en las 7 filas; fecha_col con la hora de Colombia
SELECT id_auditoria, operacion, clave, datos_antes, datos_despues, usuario,
       fecha AT TIME ZONE 'America/Bogota' AS fecha_col
  FROM auditoria
 ORDER BY id_auditoria;


/* ----------------------------------------------------------------------------
   Verificaciones de aceptación
   -------------------------------------------------------------------------- */

-- V8 · disparadores registrados, DISABLE, T05 otra vez, ENABLE
-- Resultado esperado:
--   TRG_PEDIDO_AUDITAR  AFTER EACH ROW   INSERT OR UPDATE OR DELETE  ENABLED
--   TRG_PEDIDO_VALIDAR  BEFORE EACH ROW  INSERT OR UPDATE            ENABLED
SELECT trigger_name, trigger_type, triggering_event, status
  FROM user_triggers
 WHERE trigger_name LIKE 'TRG_PEDIDO%'
 ORDER BY trigger_name;

ALTER TRIGGER trg_pedido_validar DISABLE;

-- Resultado esperado: TRG_PEDIDO_VALIDAR  DISABLED
SELECT trigger_name, status
  FROM user_triggers
 WHERE trigger_name = 'TRG_PEDIDO_VALIDAR';

-- Resultado esperado con el disparador desactivado:
--   V8 · desactivado: filas actualizadas 1; pedido 1 quedó CANCELADO (se deshace con ROLLBACK)
DECLARE
  v_estado_uno      pedido.estado%TYPE;
  v_filas_afectadas PLS_INTEGER;
BEGIN
  UPDATE pedido
     SET estado = 'CANCELADO'
   WHERE id_pedido = 1;
  v_filas_afectadas := SQL%ROWCOUNT;
  SELECT ped.estado INTO v_estado_uno FROM pedido ped WHERE ped.id_pedido = 1;
  DBMS_OUTPUT.PUT_LINE('V8 · desactivado: filas actualizadas ' || v_filas_afectadas
    || '; pedido 1 quedó ' || v_estado_uno || ' (se deshace con ROLLBACK)');
  ROLLBACK;
END;
/

ALTER TRIGGER trg_pedido_validar ENABLE;

-- Resultado esperado con el disparador activado de nuevo:
--   V8 · activado: ORA-20020: El pedido 1 está PAGADO y no puede pasar a CANCELADO.
--   V8 · pedido 1 sigue PAGADO · auditoría: 7 filas
DECLARE
  e_cambio_no_permitido EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cambio_no_permitido, -20020);
  v_estado_uno      pedido.estado%TYPE;
  v_filas_auditoria PLS_INTEGER;
BEGIN
  BEGIN
    UPDATE pedido
       SET estado = 'CANCELADO'
     WHERE id_pedido = 1;
  EXCEPTION
    WHEN e_cambio_no_permitido THEN
      DBMS_OUTPUT.PUT_LINE('V8 · activado: ' || SQLERRM);
  END;
  SELECT ped.estado INTO v_estado_uno FROM pedido ped WHERE ped.id_pedido = 1;
  SELECT COUNT(*) INTO v_filas_auditoria FROM auditoria;
  DBMS_OUTPUT.PUT_LINE('V8 · pedido 1 sigue ' || v_estado_uno
    || ' · auditoría: ' || v_filas_auditoria || ' filas');
END;
/

-- Resultado esperado: TRG_PEDIDO_AUDITAR ENABLED y TRG_PEDIDO_VALIDAR ENABLED
SELECT trigger_name, trigger_type, triggering_event, status
  FROM user_triggers
 WHERE trigger_name LIKE 'TRG_PEDIDO%'
 ORDER BY trigger_name;

-- V1 · Resultado esperado: dos filas, PACKAGE VALID y PACKAGE BODY VALID
SELECT object_type, status
  FROM user_objects
 WHERE object_name = 'PKG_QRFOODIE'
 ORDER BY object_type;

-- V2 · Resultado esperado: una fila por subprograma público y una por versión sobrecargada;
--      el privado VALIDAR_PEDIDO_ABIERTO no aparece
--   AGREGAR_LINEA     1
--   AGREGAR_LINEA     2
--   IMPORTE_SESION    (vacío)
--   REINICIAR_SESION  (vacío)
--   SE_PUEDE_PEDIR    (vacío)
--   TOTAL_PEDIDO      (vacío)
SELECT procedure_name, overload
  FROM user_procedures
 WHERE object_name = 'PKG_QRFOODIE'
   AND procedure_name IS NOT NULL
 ORDER BY 1, 2;

-- V3 · invocar el subprograma privado desde fuera del paquete
-- Resultado esperado (es el único error sin atrapar del script, y es el esperado):
--   ORA-06550: línea 2, columna <n>:
--   PLS-00302: el componente 'VALIDAR_PEDIDO_ABIERTO' se debe declarar
--   (en inglés: PLS-00302: component 'VALIDAR_PEDIDO_ABIERTO' must be declared)
BEGIN
  pkg_qrfoodie.validar_pedido_abierto(13);
END;
/
