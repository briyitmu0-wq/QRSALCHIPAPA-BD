/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: postgres/09_disparador_validar.sql · Entrega E3 (portabilidad, opcional C6)
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: PostgreSQL (SQL Editor de Supabase o laboratorio NestJS con PGlite)
   Contenido: el disparador trg_pedido_validar de 09_disparadores.sql portado a PL/pgSQL
   ========================================================================== */

-- R06 · El pedido avanza en orden: RECIBIDO -> EN_PREPARACION -> ENTREGADO -> PAGADO, y se
--       cancela solo antes de entregarse (compara OLD con NEW: un CHECK no lo puede expresar)
-- R05 · Solo se registran pedidos en mesas ACTIVAS (consulta otra tabla: mesa)
-- Mantenimiento: normaliza metodo_pago y observacion, y completa fecha_hora si llega vacía
-- Diferencias con Oracle: el código va en una función RETURNS trigger y el disparador solo
-- la llama; NEW y OLD sin dos puntos; TG_OP en lugar de INSERTING/UPDATING; se rechaza con
-- RAISE EXCEPTION (SQLSTATE P0001) en vez de RAISE_APPLICATION_ERROR; la función de un
-- BEFORE por fila termina en RETURN NEW (si devolviera NULL, la fila se omitiría sin error).
-- Tablas: pedido (disparador), mesa (lee)
-- Resultado esperado con 02_datos.sql: el pedido 1 (PAGADO) no pasa a CANCELADO;
--       un pedido en la mesa 15 (INACTIVA) se rechaza; ver 10_prueba_v9.sql

CREATE OR REPLACE FUNCTION fn_pedido_validar()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  v_estado_mesa mesa.estado%TYPE;
  v_numero_mesa mesa.numero%TYPE;
  v_permitido   char(1);
BEGIN
  -- Mantenimiento de NEW
  NEW.metodo_pago := upper(trim(NEW.metodo_pago));
  NEW.observacion := trim(NEW.observacion);
  IF TG_OP = 'INSERT' AND NEW.fecha_hora IS NULL THEN
    NEW.fecha_hora := localtimestamp;
  END IF;

  -- R05 · Validación que consulta otra tabla (sin STRICT: si no hay fila, queda NULL y la FK rechaza)
  IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.id_mesa <> OLD.id_mesa) THEN
    SELECT mes.estado, mes.numero
      INTO v_estado_mesa, v_numero_mesa
      FROM mesa mes
     WHERE mes.id_mesa = NEW.id_mesa;
    IF v_estado_mesa = 'INACTIVA' THEN
      RAISE EXCEPTION 'La mesa % está fuera de servicio y no recibe pedidos.', v_numero_mesa
        USING ERRCODE = 'P0001', HINT = 'Equivale a ORA-20021 en Oracle';
    END IF;
  END IF;

  -- R06 · Validación que compara OLD con NEW
  IF TG_OP = 'UPDATE' AND NEW.estado <> OLD.estado THEN
    v_permitido := CASE
                     WHEN OLD.estado = 'RECIBIDO'       AND NEW.estado IN ('EN_PREPARACION', 'CANCELADO') THEN 'S'
                     WHEN OLD.estado = 'EN_PREPARACION' AND NEW.estado IN ('ENTREGADO', 'CANCELADO')      THEN 'S'
                     WHEN OLD.estado = 'ENTREGADO'      AND NEW.estado = 'PAGADO'                         THEN 'S'
                     ELSE 'N'
                   END;
    IF v_permitido = 'N' THEN
      RAISE EXCEPTION 'El pedido % está % y no puede pasar a %.', OLD.id_pedido, OLD.estado, NEW.estado
        USING ERRCODE = 'P0001', HINT = 'Equivale a ORA-20020 en Oracle';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_pedido_validar ON pedido;

CREATE TRIGGER trg_pedido_validar
  BEFORE INSERT OR UPDATE ON pedido
  FOR EACH ROW
  EXECUTE FUNCTION fn_pedido_validar();
