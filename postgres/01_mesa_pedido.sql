/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: postgres/01_mesa_pedido.sql · Entrega E3 (portabilidad, opcional C6)
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: PostgreSQL (SQL Editor de Supabase o laboratorio NestJS con PGlite)
   Contenido: tablas mesa y pedido de 01_esquema.sql y sus filas de 02_datos.sql
   ========================================================================== */

-- Solo se portan las dos tablas que usa el disparador de validación. Los tipos cambian así:
-- NUMBER(n) -> integer o numeric(n) · VARCHAR2 -> varchar · DATE -> timestamp.
-- Las restricciones (PK, FK, UNIQUE, CHECK, DEFAULT) se conservan con el mismo nombre.

DROP TABLE IF EXISTS pedido;
DROP TABLE IF EXISTS mesa;

CREATE TABLE mesa (
  id_mesa    numeric(4)  CONSTRAINT pk_mesa PRIMARY KEY,
  numero     numeric(3)  NOT NULL CONSTRAINT uq_mesa_numero UNIQUE,
  codigo_qr  varchar(20) NOT NULL CONSTRAINT uq_mesa_codigo_qr UNIQUE,
  capacidad  numeric(2)  NOT NULL CONSTRAINT ck_mesa_capacidad CHECK (capacidad BETWEEN 1 AND 12),
  estado     varchar(10) DEFAULT 'ACTIVA' NOT NULL
             CONSTRAINT ck_mesa_estado CHECK (estado IN ('ACTIVA', 'INACTIVA'))
);

CREATE TABLE pedido (
  id_pedido   numeric(8)   CONSTRAINT pk_pedido PRIMARY KEY,
  id_mesa     numeric(4)   NOT NULL CONSTRAINT fk_pedido_mesa REFERENCES mesa (id_mesa),
  fecha_hora  timestamp    NOT NULL,
  estado      varchar(15)  DEFAULT 'RECIBIDO' NOT NULL
              CONSTRAINT ck_pedido_estado CHECK (estado IN
                ('RECIBIDO', 'EN_PREPARACION', 'ENTREGADO', 'PAGADO', 'CANCELADO')),
  metodo_pago varchar(10)
              CONSTRAINT ck_pedido_metodo_pago CHECK (metodo_pago IN
                ('EFECTIVO', 'TARJETA', 'NEQUI', 'DAVIPLATA')),
  observacion varchar(200)
);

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
INSERT INTO mesa (id_mesa, numero, codigo_qr, capacidad, estado) VALUES (15, 15, 'QR-MG-15', 4, 'INACTIVA');  -- caso límite: mesa fuera de servicio

INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (1, 3, TIMESTAMP '2026-10-16 19:05', 'PAGADO', 'NEQUI', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (2, 7, TIMESTAMP '2026-10-16 19:20', 'PAGADO', 'EFECTIVO', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (3, 1, TIMESTAMP '2026-10-16 19:42', 'PAGADO', 'TARJETA', 'Hamburguesa sin cebolla');
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (4, 4, TIMESTAMP '2026-10-16 20:10', 'PAGADO', 'DAVIPLATA', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (5, 13, TIMESTAMP '2026-10-16 20:35', 'PAGADO', 'EFECTIVO', 'Mesa de cumpleaños');
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (6, 5, TIMESTAMP '2026-10-17 18:50', 'PAGADO', 'NEQUI', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (7, 2, TIMESTAMP '2026-10-17 19:15', 'CANCELADO', NULL, 'El cliente se retiró');  -- caso límite: pedido cancelado
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (8, 9, TIMESTAMP '2026-10-17 19:30', 'PAGADO', 'TARJETA', NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (9, 6, TIMESTAMP '2026-10-17 20:05', 'ENTREGADO', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (10, 8, TIMESTAMP '2026-10-17 20:40', 'ENTREGADO', NULL, 'Salsas aparte');
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (11, 10, TIMESTAMP '2026-10-18 19:00', 'EN_PREPARACION', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (12, 3, TIMESTAMP '2026-10-18 19:10', 'EN_PREPARACION', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (13, 11, TIMESTAMP '2026-10-18 19:25', 'RECIBIDO', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (14, 12, TIMESTAMP '2026-10-18 19:30', 'RECIBIDO', NULL, NULL);
INSERT INTO pedido (id_pedido, id_mesa, fecha_hora, estado, metodo_pago, observacion) VALUES (15, 14, TIMESTAMP '2026-10-18 19:45', 'RECIBIDO', NULL, NULL);
