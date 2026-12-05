/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 09_disparadores.sql · Entrega E3
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: tabla auditoria, disparador de validación y mantenimiento, disparador de auditoría
   ========================================================================== */

-- Los dos disparadores están sobre pedido, la tabla con más movimiento del negocio:
-- cada pedido se crea desde el QR y cambia de estado varias veces hasta que se paga.
-- Errores propios de los disparadores (RAISE_APPLICATION_ERROR):
--   -20020 cambio de estado no permitido (R06)
--   -20021 pedido en una mesa INACTIVA (R05)
-- Ningún disparador por fila consulta su propia tabla (pedido): la validación compara
-- :OLD con :NEW y solo consulta mesa; la auditoría solo inserta en auditoria.
-- Las pruebas están en 10_pruebas.sql (T04, T05 y T06).


-- R11 · Todo cambio en un pedido (alta, cambio y borrado) queda registrado con quién y cuándo
-- Tabla de auditoría: una fila por fila afectada en pedido
CREATE TABLE auditoria (
  id_auditoria  NUMBER GENERATED ALWAYS AS IDENTITY
                CONSTRAINT pk_auditoria PRIMARY KEY,
  tabla         VARCHAR2(30)  NOT NULL,
  operacion     VARCHAR2(6)   NOT NULL
                CONSTRAINT ck_auditoria_operacion CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE')),
  clave         VARCHAR2(40)  NOT NULL,
  datos_antes   VARCHAR2(400),
  datos_despues VARCHAR2(400),
  usuario       VARCHAR2(128) NOT NULL,
  fecha         TIMESTAMP WITH TIME ZONE NOT NULL
);


-- R06 · El pedido avanza en orden: RECIBIDO -> EN_PREPARACION -> ENTREGADO -> PAGADO, y se
--       cancela solo antes de entregarse. Un CHECK no lo puede expresar porque compara el
--       estado anterior (:OLD) con el nuevo (:NEW); el CHECK de 01 solo mira el valor nuevo.
-- R05 · Solo se registran pedidos en mesas ACTIVAS: hay que consultar otra tabla (mesa),
--       cosa que un CHECK tampoco puede hacer.
-- Mantenimiento: normaliza metodo_pago (mayúsculas, sin espacios) y observacion (sin
--       espacios a los lados), y completa fecha_hora con la hora del servidor si llega vacía.
-- Tablas: pedido (disparador), mesa (lee)
-- Excepciones: -20020 (R06) y -20021 (R05); NO_DATA_FOUND no se trata: la FK fk_pedido_mesa
--       rechaza una mesa inexistente
-- Resultado esperado con 02_datos.sql: el pedido 1 (PAGADO) no pasa a CANCELADO (-20020);
--       un pedido en la mesa 15 (INACTIVA) se rechaza (-20021); '  nequi ' se guarda 'NEQUI'
CREATE OR REPLACE TRIGGER trg_pedido_validar
  BEFORE INSERT OR UPDATE ON pedido
  FOR EACH ROW
DECLARE
  v_estado_mesa mesa.estado%TYPE;
  v_numero_mesa mesa.numero%TYPE;
  v_permitido   CHAR(1);
BEGIN
  -- Mantenimiento de :NEW
  :NEW.metodo_pago := UPPER(TRIM(:NEW.metodo_pago));
  :NEW.observacion := TRIM(:NEW.observacion);
  IF INSERTING AND :NEW.fecha_hora IS NULL THEN
    :NEW.fecha_hora := SYSDATE;
  END IF;

  -- R05 · Validación que consulta otra tabla
  IF INSERTING OR (UPDATING AND :NEW.id_mesa <> :OLD.id_mesa) THEN
    BEGIN
      SELECT mes.estado, mes.numero
        INTO v_estado_mesa, v_numero_mesa
        FROM mesa mes
       WHERE mes.id_mesa = :NEW.id_mesa;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_estado_mesa := NULL;  -- la FK fk_pedido_mesa rechaza la fila después
    END;
    IF v_estado_mesa = 'INACTIVA' THEN
      RAISE_APPLICATION_ERROR(-20021,
        'La mesa ' || v_numero_mesa || ' está fuera de servicio y no recibe pedidos.');
    END IF;
  END IF;

  -- R06 · Validación que compara :OLD con :NEW
  IF UPDATING AND :NEW.estado <> :OLD.estado THEN
    v_permitido := CASE
                     WHEN :OLD.estado = 'RECIBIDO'       AND :NEW.estado IN ('EN_PREPARACION', 'CANCELADO') THEN 'S'
                     WHEN :OLD.estado = 'EN_PREPARACION' AND :NEW.estado IN ('ENTREGADO', 'CANCELADO')      THEN 'S'
                     WHEN :OLD.estado = 'ENTREGADO'      AND :NEW.estado = 'PAGADO'                         THEN 'S'
                     ELSE 'N'
                   END;
    IF v_permitido = 'N' THEN
      RAISE_APPLICATION_ERROR(-20020,
        'El pedido ' || :OLD.id_pedido || ' está ' || :OLD.estado
        || ' y no puede pasar a ' || :NEW.estado || '.');
    END IF;
  END IF;
END trg_pedido_validar;
/


-- R11 · Auditoría de pedido: una fila en auditoria por cada fila insertada, cambiada o borrada
-- Tablas: pedido (disparador), auditoria (inserta)
-- Resultado esperado con 02_datos.sql: ver T04 a T06 en 10_pruebas.sql; el DELETE deja
--       datos_antes lleno y datos_despues NULL; el INSERT, al revés
CREATE OR REPLACE TRIGGER trg_pedido_auditar
  AFTER INSERT OR UPDATE OR DELETE ON pedido
  FOR EACH ROW
DECLARE
  v_operacion auditoria.operacion%TYPE;
  v_antes     auditoria.datos_antes%TYPE;
  v_despues   auditoria.datos_despues%TYPE;
BEGIN
  IF INSERTING THEN
    v_operacion := 'INSERT';
  ELSIF UPDATING THEN
    v_operacion := 'UPDATE';
  ELSIF DELETING THEN
    v_operacion := 'DELETE';
  END IF;

  IF UPDATING OR DELETING THEN
    v_antes := 'mesa=' || :OLD.id_mesa || '; estado=' || :OLD.estado
            || '; metodo_pago=' || :OLD.metodo_pago || '; observacion=' || :OLD.observacion;
  END IF;
  IF INSERTING OR UPDATING THEN
    v_despues := 'mesa=' || :NEW.id_mesa || '; estado=' || :NEW.estado
              || '; metodo_pago=' || :NEW.metodo_pago || '; observacion=' || :NEW.observacion;
  END IF;

  INSERT INTO auditoria (tabla, operacion, clave, datos_antes, datos_despues, usuario, fecha)
  VALUES ('PEDIDO', v_operacion, TO_CHAR(NVL(:NEW.id_pedido, :OLD.id_pedido)),
          v_antes, v_despues, USER, SYSTIMESTAMP);
END trg_pedido_auditar;
/
