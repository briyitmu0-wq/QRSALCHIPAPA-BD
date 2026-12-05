/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 01_esquema.sql · Entrega E1
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: CREATE TABLE con PK, FK, NOT NULL, UNIQUE, CHECK y DEFAULT, en orden ejecutable
   ========================================================================== */

-- Una sección por tabla, en orden de dependencia: primero las que no tienen FK.
-- Nombres de restricción: pk_<tabla>, fk_<hija>_<padre>, uq_<tabla>_<col>, ck_<tabla>_<col>.

-- mesa · mesas del local; cada una tiene un código QR único que abre el menú (R04)
CREATE TABLE mesa (
  id_mesa    NUMBER(4)    CONSTRAINT pk_mesa PRIMARY KEY,
  numero     NUMBER(3)    NOT NULL
             CONSTRAINT uq_mesa_numero UNIQUE,
  codigo_qr  VARCHAR2(20) NOT NULL
             CONSTRAINT uq_mesa_codigo_qr UNIQUE,
  capacidad  NUMBER(2)    NOT NULL
             CONSTRAINT ck_mesa_capacidad CHECK (capacidad BETWEEN 1 AND 12),
  estado     VARCHAR2(10) DEFAULT 'ACTIVA' NOT NULL
             CONSTRAINT ck_mesa_estado CHECK (estado IN ('ACTIVA', 'INACTIVA'))
);

-- producto · platos del menú de Max Gordo's con su precio vigente
CREATE TABLE producto (
  id_producto NUMBER(6)    CONSTRAINT pk_producto PRIMARY KEY,
  nombre      VARCHAR2(60) NOT NULL
              CONSTRAINT uq_producto_nombre UNIQUE,
  categoria   VARCHAR2(20) NOT NULL
              CONSTRAINT ck_producto_categoria CHECK (categoria IN
                ('PAPA-COM', 'PATACONAZO', 'HAMBURGUESA', 'SALCHIPAPA',
                 'CHUZO', 'PERRO', 'SANDWICH', 'MAZORCA', 'MENU GORDITOS')),
  precio      NUMBER(8)    NOT NULL
              CONSTRAINT ck_producto_precio CHECK (precio > 0),
  destacado   CHAR(1)      DEFAULT 'N' NOT NULL
              CONSTRAINT ck_producto_destacado CHECK (destacado IN ('S', 'N')),
  disponible  CHAR(1)      DEFAULT 'S' NOT NULL
              CONSTRAINT ck_producto_disponible CHECK (disponible IN ('S', 'N'))
);

-- ingrediente · insumos de cocina con su existencia actual
CREATE TABLE ingrediente (
  id_ingrediente NUMBER(6)    CONSTRAINT pk_ingrediente PRIMARY KEY,
  nombre         VARCHAR2(40) NOT NULL
                 CONSTRAINT uq_ingrediente_nombre UNIQUE,
  unidad         VARCHAR2(3)  NOT NULL
                 CONSTRAINT ck_ingrediente_unidad CHECK (unidad IN ('KG', 'UND', 'L')),
  existencia     NUMBER(8,2)  DEFAULT 0 NOT NULL
                 CONSTRAINT ck_ingrediente_existencia CHECK (existencia >= 0)
);

-- producto_ingrediente · tabla intermedia N:M: qué ingredientes lleva cada producto
CREATE TABLE producto_ingrediente (
  id_producto    NUMBER(6) NOT NULL
                 CONSTRAINT fk_producto_ingrediente_producto REFERENCES producto (id_producto),
  id_ingrediente NUMBER(6) NOT NULL
                 CONSTRAINT fk_producto_ingrediente_ingrediente REFERENCES ingrediente (id_ingrediente),
  CONSTRAINT pk_producto_ingrediente PRIMARY KEY (id_producto, id_ingrediente)
);

-- pedido · pedido hecho desde el QR de una mesa
CREATE TABLE pedido (
  id_pedido   NUMBER(8)     CONSTRAINT pk_pedido PRIMARY KEY,
  id_mesa     NUMBER(4)     NOT NULL
              CONSTRAINT fk_pedido_mesa REFERENCES mesa (id_mesa),
  fecha_hora  DATE          NOT NULL,
  estado      VARCHAR2(15)  DEFAULT 'RECIBIDO' NOT NULL
              CONSTRAINT ck_pedido_estado CHECK (estado IN
                ('RECIBIDO', 'EN_PREPARACION', 'ENTREGADO', 'PAGADO', 'CANCELADO')),
  metodo_pago VARCHAR2(10)
              CONSTRAINT ck_pedido_metodo_pago CHECK (metodo_pago IN
                ('EFECTIVO', 'TARJETA', 'NEQUI', 'DAVIPLATA')),
  observacion VARCHAR2(200)
);

-- detalle_pedido · entidad débil: líneas de cada pedido, PK (id_pedido, linea)
CREATE TABLE detalle_pedido (
  id_pedido       NUMBER(8) NOT NULL
                  CONSTRAINT fk_detalle_pedido_pedido REFERENCES pedido (id_pedido),
  linea           NUMBER(3) NOT NULL,
  id_producto     NUMBER(6) NOT NULL
                  CONSTRAINT fk_detalle_pedido_producto REFERENCES producto (id_producto),
  cantidad        NUMBER(3) DEFAULT 1 NOT NULL
                  CONSTRAINT ck_detalle_pedido_cantidad CHECK (cantidad BETWEEN 1 AND 20),
  precio_unitario NUMBER(8) NOT NULL
                  CONSTRAINT ck_detalle_pedido_precio_unitario CHECK (precio_unitario > 0),
  CONSTRAINT pk_detalle_pedido PRIMARY KEY (id_pedido, linea)
);
