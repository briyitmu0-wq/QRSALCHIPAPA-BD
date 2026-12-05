/* ============================================================================
   COM32 · Proyecto integrador · Grupo NN · Max Gordo's · comidas rápidas en Barranquilla con pedidos por QR desde la mesa
   Script: 00_limpiar.sql · Entrega E1, ampliado en E2 y E3
   Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés
   Entorno: Oracle APEX (apex.oracle.com), SQL Workshop > SQL Scripts
   Contenido: DROP de todos los objetos del proyecto, en orden inverso de dependencia
   ========================================================================== */

-- Elimina los objetos del proyecto para ejecutar todo desde un esquema limpio.
-- La primera vez los objetos no existen: APEX informa ORA-04080 en cada DROP TRIGGER,
-- ORA-04043 en cada DROP PACKAGE, DROP PROCEDURE o DROP FUNCTION y ORA-00942 en cada
-- DROP TABLE. Son esperados y se ignoran.

-- Disparadores de la Entrega 3 (09_disparadores.sql)
DROP TRIGGER trg_pedido_auditar;
DROP TRIGGER trg_pedido_validar;

-- Paquete de la Entrega 3 (08_paquete.sql): DROP PACKAGE borra especificación y cuerpo
DROP PACKAGE pkg_qrfoodie;

-- Subprogramas de la Entrega 2 (05_funciones.sql y 04_procedimientos.sql)
DROP FUNCTION  fn_se_puede_pedir;
DROP FUNCTION  fn_total_pedido;
DROP PROCEDURE pr_reponer_agotados;
DROP PROCEDURE pr_avanzar_estado;
DROP PROCEDURE pr_agregar_linea;
DROP PROCEDURE pr_crear_pedido;

-- Tabla de auditoría de la Entrega 3 (09_disparadores.sql)
DROP TABLE auditoria            PURGE;

-- Tablas de la Entrega 1: primero las hijas (con FK), después las padres.
DROP TABLE detalle_pedido       PURGE;
DROP TABLE pedido               PURGE;
DROP TABLE producto_ingrediente PURGE;
DROP TABLE ingrediente          PURGE;
DROP TABLE producto             PURGE;
DROP TABLE mesa                 PURGE;
