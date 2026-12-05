---
title: "Max Gordo's · QRFoodie — Manual técnico"
---

# Max Gordo's · QRFoodie — Manual técnico

COM32 · Programación en Base de Datos · 2026-III · Proyecto integrador · Entrega 3 (final) · Docente: Kevin Erney De Alba Pomárico

Grupo: N.º NN · Negocio: Max Gordo's · Entrega: E3 · final · Entorno: Oracle APEX + Supabase

GRUPO N.º: NN · TÍTULO DEL PROYECTO: SISTEMA WEB DE PEDIDOS DIGITALES POR QR · QRFOODIE · MAX GORDO'S

## Integrantes y control de versiones

| Integrante | Código | Correo institucional |
|---|---|---|
| BRIYIT PAOLA MUÑOZ ACUÑA | 1044216775 | bpmunoz@unibarranquilla.edu.co  |
| FREDYS ENRIQUE CABARCAS MONTES | 1047039640 | fecabarcas@unibarranquilla.edu.co  |
| SAMUEL ANDRES BENAVIDES GARCIA | 1044613390 | sabenavides@unibarranquilla.edu.co  |

| Entrega | Fecha | Secciones agregadas o modificadas | Responsable de la revisión |
|---|---|---|---|
| E1 | 23/10/2026 | Registro del grupo; secciones 1, 2, 3, 4, 11, 12 y 13 | Kevin Erney De Alba Pomárico |
| E2 | 22/11/2026 | Secciones 3, 5, 6, 7 (no aplica), 11, 12 y 13; 1.4 (objetivo E2). Scripts: 00 ampliado; 02 completo (en E1 se subió incompleto, sin pedidos ni líneas); 04, 05 y 06 nuevos | Kevin Erney De Alba Pomárico |
| E3 | 09/12/2026 | Portada del manual; regla R11 y reglas llevadas al paquete y a los disparadores en 3; secciones 8 a 14. Scripts: 00 ampliado; 08, 09, 10 y postgres/ nuevos | Kevin Erney De Alba Pomárico |

## Registro del grupo <small>(E1 · reemplaza la hoja de registro)</small>

| Dato | Valor |
|---|---|
| Número de grupo | NN [completar] |
| Negocio, en una frase | Max Gordo's: restaurante de comidas rápidas de Barranquilla que recibirá los pedidos de sus mesas por código QR |
| Nombre del espacio de trabajo en APEX | UNIBARRANQUILLA_QRFOODIE |
| Dirección del espacio de trabajo (apex.oracle.com) | SQL \| Oracle Database Actions |
| Esquema donde se ejecutan los scripts | WKSP_UNIBARRANQUILLAQRFOODIE |

## Portada del manual técnico <small>(E3)</small>

| Dato | Valor |
|---|---|
| Grupo | NN [completar] |
| Integrantes | Muñoz Acuña Briyit Paola · usuario GitHub [completar]<br>Cabarcas Montes Fredys Enrique · usuario GitHub [completar]<br>Benavides García Samuel Andrés · usuario GitHub [completar] |
| Negocio | Max Gordo's · QRFoodie: pedidos por código QR desde la mesa en un restaurante de comidas rápidas de Barranquilla. El cliente escanea el QR, ve solo los platos que se pueden pedir y envía el pedido; la cocina lo prepara y la caja lo cobra. |
| Workspace APEX | UNIBARRANQUILLA_QRFOODIE · esquema WKSP_UNIBARRANQUILLAQRFOODIE |
| Repositorio | https://github.com/<usuario>/com32-gNN [completar] |
| Manual publicado | https://<usuario>.github.io/com32-gNN/ [completar] |
| Commit evaluado | [completar] (hash corto del último commit antes del cierre) |

## 1 · El negocio <small>(E1 · RA1)</small>

**1.1 · qué hace el negocio, en un párrafo: qué vende o presta, a quién y cómo registra hoy la información**

Max Gordo's es un restaurante de comidas rápidas que queda en Barranquilla y es bastante conocido en la ciudad; de hecho, Radio Nacional de Colombia lo nombra entre los sitios de comida rápida más famosos de Barranquilla. Allí venden salchipapas, pataconazos, chuzos desgranados, hamburguesas, Papa-Com, perros, sándwiches y mazorcas, y los precios van desde $28.000 hasta $108.000. La mayoría de sus clientes son familias y grupos de amigos que van a comer al local. Actualmente, cuando el cliente llega, el mesero le muestra la carta, le toma el pedido y lo lleva a la cocina. Si algún plato no está disponible, el cliente se entera porque el mesero se lo dice, ya que el menú que tienen en internet no está conectado con lo que hay en la cocina ni con lo que pidió cada mesa.

**1.2 · qué resuelve el sistema: qué decisiones apoya y qué errores evita**

El sistema le asigna a cada mesa su propio código QR. El cliente lo escanea, ve el menú con los platos que sí están disponibles y envía su pedido, que queda guardado con el número de la mesa, la fecha y la hora. Esto apoya al restaurante, por ejemplo, a ver cuánto vendió cada mesa o cada producto en el día y qué pedidos todavía están pendientes en la cocina. También evita retrasos en los pedidos, porque muchas veces, cuando el restaurante está lleno, los clientes tienen que esperar a que el mesero vuelva a su mesa para tomarles el pedido; con el QR lo pueden hacer apenas se sientan. Además, se evitan errores como cobrar un precio diferente al del menú o anotar el pedido en otra mesa.

| Proceso del negocio | Datos que genera | Tablas donde se guardan |
|---|---|---|
| Asignar mesas y códigos QR | Número de mesa, código QR, capacidad, estado | mesa |
| Publicar el menú | Nombre, categoría, precio, destacado, disponible | producto |
| Controlar insumos de cocina | Ingredientes, unidad, existencia y receta de cada plato | ingrediente, producto_ingrediente |
| Recibir el pedido desde el QR | Mesa, fecha y hora, estado, método de pago, líneas con cantidad y precio | pedido, detalle_pedido |

**1.3 · problema y justificación: qué falla hoy en el registro de la información y por qué conviene resolverlo en la base de datos. cite al menos una fuente real**

Problema: En Max Gordo's, como en muchos restaurantes de la ciudad, el pedido depende de que el mesero esté libre para tomarlo, anotarlo y llevarlo a la cocina. Cuando el local está lleno, los clientes tienen que esperar bastante, a veces se anotan mal los platos o se piden cosas que ya no hay. Esto no es algo que pase solo aquí: Gutiérrez Fernández et al. (2020) estudiaron un restaurante de Barranquilla y encontraron que los fines de semana y en días de promociones se forman filas de espera en el proceso de pedidos, lo que genera quejas de los clientes. Es decir, aunque la comida sea buena, la demora en la atención afecta la experiencia del cliente.

Justificación. Llevar las reglas a la base de datos garantiza que se cumplan sin importar la aplicación que registre el pedido (la página web, APEX o un cajero): Oracle recomienda expresar las reglas de negocio como restricciones de integridad declarativas, que la base de datos valida en cada inserción o actualización (Oracle, Database Concepts 19c, cap. «Data Integrity»). Así, un precio en cero, una cantidad fuera de rango o un código QR repetido se rechazan antes de llegar a cocina, y los bloques PL/SQL calculan totales y detectan platos agotados con los mismos datos que usa el restaurante.

| Objetivo | Enunciado medible | Entrega en que se cumple |
|---|---|---|
| General | Desarrollar una página web que permita a los clientes de Max Gordo's realizar pedidos escaneando el código QR de su mesa, con el menú y su disponibilidad gestionados en tiempo real desde la base de datos, sin que un mesero tenga que tomar el pedido. | Final |
| Específico 1 | Implementar el modelo relacional físico en Oracle APEX con restricciones CHECK, UNIQUE y FK. | E1 |
| Específico 2 | Programar en 04_procedimientos.sql, 05_funciones.sql y 06_cursores.sql cuatro procedimientos, dos funciones y dos cursores que verifican la disponibilidad de productos y la integridad de los montos (reglas R01, R02 y R05 a R10), y comprobar cada subprograma con al menos un caso ordinario y uno límite en la matriz de pruebas (23 casos). | E2 |
| Específico 3 | Integrar la página web de pedidos por QR con la base de datos y verificar que un pedido de prueba desde tres mesas distintas llega a cocina con su total correcto. | Final |

## 2 · Modelo de datos <small>(E1 · se actualiza en E2 y F si el esquema cambia)</small>

> **EVIDENCIA · INSERTE AQUÍ LA CAPTURA** · 2.1 · Diagrama relacional: tablas, llaves primarias y foráneas y cardinalidad de cada relación. Se señalan la relación N:M con su tabla intermedia y la entidad débil.
>
> Diagrama generado en phpMyAdmin a partir del mismo modelo; los tipos de Oracle (NUMBER, VARCHAR2, DATE) están en el diccionario de datos 2.2.

![Diagrama relacional](img/diagrama_er.png)

| Relación | Tablas | Tipo | Cómo se implementa |
|---|---|---|---|
| 1:N | mesa → pedido; producto → detalle_pedido | Uno a muchos | FK pedido.id_mesa → mesa.id_mesa y FK detalle_pedido.id_producto → producto.id_producto, ambas NOT NULL |
| N:M | producto ↔ ingrediente | Muchos a muchos | Tabla intermedia producto_ingrediente con PK compuesta (id_producto, id_ingrediente); cada columna es FK a su tabla |
| Entidad débil | pedido → detalle_pedido | 1:N identificadora | PK compuesta (id_pedido, linea); id_pedido es FK a la tabla dueña pedido: una línea no existe sin su pedido |

2.2 · Diccionario de datos (una fila por columna; se repite la tabla por cada tabla del esquema)

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
|---|---|---|---|---|
| mesa | id_mesa | NUMBER(4) | PK pk_mesa | Identificador de la mesa |
| mesa | numero | NUMBER(3) | NOT NULL, UNIQUE uq_mesa_numero | Número visible de la mesa en el local |
| mesa | codigo_qr | VARCHAR2(20) | NOT NULL, UNIQUE uq_mesa_codigo_qr | Código impreso en el QR que identifica la mesa (R04) |
| mesa | capacidad | NUMBER(2) | NOT NULL, CHECK ck_mesa_capacidad (1 a 12) | Número de puestos |
| mesa | estado | VARCHAR2(10) | NOT NULL, DEFAULT 'ACTIVA', CHECK ck_mesa_estado (ACTIVA, INACTIVA) | Indica si la mesa está en servicio |
| producto | id_producto | NUMBER(6) | PK pk_producto | Identificador del plato |
| producto | nombre | VARCHAR2(60) | NOT NULL, UNIQUE uq_producto_nombre | Nombre del plato en el menú |
| producto | categoria | VARCHAR2(20) | NOT NULL, CHECK ck_producto_categoria (9 categorías del menú) | Sección del menú donde aparece |
| producto | precio | NUMBER(8) | NOT NULL, CHECK ck_producto_precio (> 0) | Precio vigente en pesos (R01) |
| producto | destacado | CHAR(1) | NOT NULL, DEFAULT 'N', CHECK ck_producto_destacado (S, N) | Plato marcado con estrella en el menú |
| producto | disponible | CHAR(1) | NOT NULL, DEFAULT 'S', CHECK ck_producto_disponible (S, N) | Si el plato se muestra en el menú QR |
| ingrediente | id_ingrediente | NUMBER(6) | PK pk_ingrediente | Identificador del insumo |
| ingrediente | nombre | VARCHAR2(40) | NOT NULL, UNIQUE uq_ingrediente_nombre | Nombre del insumo |
| ingrediente | unidad | VARCHAR2(3) | NOT NULL, CHECK ck_ingrediente_unidad (KG, UND, L) | Unidad en que se mide la existencia |
| ingrediente | existencia | NUMBER(8,2) | NOT NULL, DEFAULT 0, CHECK ck_ingrediente_existencia (>= 0) | Cantidad disponible en cocina (R02) |
| producto_ingrediente | id_producto | NUMBER(6) | PK pk_producto_ingrediente, FK fk_producto_ingrediente_producto | Plato que usa el ingrediente |
| producto_ingrediente | id_ingrediente | NUMBER(6) | PK pk_producto_ingrediente, FK fk_producto_ingrediente_ingrediente | Ingrediente que lleva el plato |
| pedido | id_pedido | NUMBER(8) | PK pk_pedido | Número del pedido |
| pedido | id_mesa | NUMBER(4) | NOT NULL, FK fk_pedido_mesa | Mesa desde la que se escaneó el QR |
| pedido | fecha_hora | DATE | NOT NULL | Momento en que se envió el pedido |
| pedido | estado | VARCHAR2(15) | NOT NULL, DEFAULT 'RECIBIDO', CHECK ck_pedido_estado | Etapa: RECIBIDO, EN_PREPARACION, ENTREGADO, PAGADO, CANCELADO (R05) |
| pedido | metodo_pago | VARCHAR2(10) | CHECK ck_pedido_metodo_pago (EFECTIVO, TARJETA, NEQUI, DAVIPLATA); NULL hasta pagar | Forma de pago del pedido (R05) |
| pedido | observacion | VARCHAR2(200) | Opcional | Indicaciones del cliente a cocina |
| detalle_pedido | id_pedido | NUMBER(8) | PK pk_detalle_pedido, FK fk_detalle_pedido_pedido | Pedido dueño de la línea |
| detalle_pedido | linea | NUMBER(3) | PK pk_detalle_pedido | Consecutivo de la línea dentro del pedido |
| detalle_pedido | id_producto | NUMBER(6) | NOT NULL, FK fk_detalle_pedido_producto | Plato pedido |
| detalle_pedido | cantidad | NUMBER(3) | NOT NULL, DEFAULT 1, CHECK ck_detalle_pedido_cantidad (1 a 20) | Unidades pedidas (R03) |
| detalle_pedido | precio_unitario | NUMBER(8) | NOT NULL, CHECK ck_detalle_pedido_precio_unitario (> 0) | Precio cobrado al momento del pedido (R01) |

**2.3 · normalización: en qué forma normal está el esquema y, si hay una desnormalización deliberada, por qué**

El esquema está en tercera forma normal: cada tabla tiene una llave primaria, todos sus atributos son atómicos (1FN), en las tablas con llave compuesta (producto_ingrediente y detalle_pedido) ningún atributo depende solo de una parte de la llave (2FN) y no hay dependencias transitivas entre atributos no clave (3FN). El total del pedido no se guarda: se calcula a partir de sus líneas (R01).

Hay una desnormalización deliberada: detalle_pedido.precio_unitario repite el precio del producto en el momento del pedido. Se conserva así para que, si el restaurante cambia un precio del menú, los pedidos ya registrados mantengan el valor que realmente se cobró. La categoría del producto se maneja como un dominio fijo con CHECK, porque son las nueve secciones estables del menú y no tienen atributos propios.

## 3 · Catálogo de reglas de negocio <small>(E1 · crece en E2 y F)</small>

| Regla | Enunciado | Tablas | Implementada en | Script | Entrega | Responsable |
|---|---|---|---|---|---|---|
| R01 | El total de un pedido es la suma de cantidad × precio_unitario de sus líneas, y ningún precio puede ser cero o negativo | detalle_pedido, producto, pedido | CHECK de precios; bloque anónimo (E1); función fn_total_pedido (E2); pkg_qrfoodie.total_pedido (E3) | 01_esquema.sql; 03_validaciones.sql; 05_funciones.sql; 08_paquete.sql | E1, E2 y E3 | Muñoz Acuña Briyit Paola |
| R02 | Un producto con algún ingrediente agotado (existencia 0) no se ofrece en el menú QR; la existencia nunca es negativa | producto, producto_ingrediente, ingrediente | CHECK ck_ingrediente_existencia; bloque anónimo (E1); función fn_se_puede_pedir (E2); pkg_qrfoodie.se_puede_pedir (E3) | 01_esquema.sql; 03_validaciones.sql; 05_funciones.sql; 08_paquete.sql | E1, E2 y E3 | Cabarcas Montes Fredys Enrique |
| R03 | Cada línea de pedido tiene una cantidad entre 1 y 20 unidades | detalle_pedido | CHECK ck_detalle_pedido_cantidad; constante pkg_qrfoodie.c_max_cantidad_linea (E3) | 01_esquema.sql; 08_paquete.sql | E1 y E3 | Benavides García Samuel Andrés |
| R04 | Cada mesa tiene un número y un código QR únicos, para saber de qué mesa llega cada pedido | mesa | UNIQUE uq_mesa_numero y uq_mesa_codigo_qr; NOT NULL | 01_esquema.sql | E1 | Benavides García Samuel Andrés |
| R05 | Solo se registran pedidos en mesas ACTIVAS y con productos disponibles | pedido, mesa, producto | CHECK ck_mesa_estado y ck_producto_disponible (E1); procedimiento pr_crear_pedido para la mesa y pr_agregar_linea para el producto (E2); disparador trg_pedido_validar (E3) | 01_esquema.sql; 04_procedimientos.sql; 09_disparadores.sql | E1, E2 y E3 | Muñoz Acuña Briyit Paola |
| R06 | El pedido solo toma los estados RECIBIDO, EN_PREPARACION, ENTREGADO, PAGADO o CANCELADO, en ese orden; se cancela solo antes de entregarse y el método de pago es uno de los aceptados por el local | pedido | CHECK ck_pedido_estado y ck_pedido_metodo_pago (E1); procedimiento pr_avanzar_estado (E2); disparador trg_pedido_validar (E3) | 01_esquema.sql; 04_procedimientos.sql; 09_disparadores.sql | E1, E2 y E3 | Cabarcas Montes Fredys Enrique |
| R07 | Una línea solo se agrega a un pedido RECIBIDO y con el precio vigente del menú | pedido, producto, detalle_pedido | Procedimiento pr_agregar_linea; pkg_qrfoodie.agregar_linea, sobrecargado, con validar_pedido_abierto privado (E3) | 04_procedimientos.sql; 08_paquete.sql | E2 y E3 | Benavides García Samuel Andrés |
| R08 | Los ingredientes agotados se reponen con una cantidad positiva; al reponerlos sus platos vuelven a poderse pedir | ingrediente | Procedimiento pr_reponer_agotados | 04_procedimientos.sql | E2 | Cabarcas Montes Fredys Enrique |
| R09 | La cuenta abierta de una mesa reúne las líneas de sus pedidos que no están PAGADO ni CANCELADO | pedido, mesa, detalle_pedido, producto | Cursor explícito c_cuenta_mesa (con parámetro) | 06_cursores.sql | E2 | Benavides García Samuel Andrés |
| R10 | Las ventas del restaurante solo cuentan los pedidos PAGADO | pedido, detalle_pedido, producto | Cursor FOR c_ventas_categoria | 06_cursores.sql | E2 | Muñoz Acuña Briyit Paola |
| R11 | Todo cambio en un pedido (alta, cambio de estado o de datos y borrado) queda registrado con la operación, el pedido, los datos antes y después, el usuario y la fecha con zona horaria | pedido, auditoria | Tabla auditoria y disparador trg_pedido_auditar | 09_disparadores.sql | E3 | Benavides García Samuel Andrés |

## 4 · Bloques de validación <small>(E1 · RA1 · 03_validaciones.sql)</small>

| Regla | Técnicas PL/SQL que usa | Resultado esperado | Resultado obtenido |
|---|---|---|---|
| R01 | Constante c_pedido_revisado; variables v_lineas y v_total_pedido; SELECT COUNT y SUM … INTO; NVL; DBMS_OUTPUT | R01 · Pedido 5 · Líneas: 2 · Total: 750000 | R01 · Pedido 5 · Líneas: 2 · Total: 750000 |
| R02 | Constante c_existencia_agotada; variable v_productos_afectados; SELECT COUNT(DISTINCT) … INTO con JOIN; DBMS_OUTPUT | R02 · Productos con ingrediente agotado: 5 | R02 · Productos con ingrediente agotado: 5 |

**4.1 · SALIDA OBTENIDA**

```sql
R01 · Pedido 5 · Líneas: 2 · Total: 750000
R02 · Productos con ingrediente agotado: 5
```

## 5 · Subprogramas <small>(E2 · RA2 · RA3 · 04_procedimientos.sql y 05_funciones.sql)</small>

| Nombre | Tipo | Parámetros (modo y tipo) | Devuelve | Excepciones | Ejemplo de invocación |
|---|---|---|---|---|---|
| pr_crear_pedido | Procedimiento | p_codigo_qr IN VARCHAR2(20)<br>p_observacion IN VARCHAR2(200) DEFAULT NULL<br>p_id_pedido OUT NUMBER(8) | Inserta 1 fila en pedido (RECIBIDO); devuelve el número en p_id_pedido | NO_DATA_FOUND → -20002<br>-20001 | pr_crear_pedido('QR-MG-03', 'Salsas aparte', v_id_nuevo);  (posicional) |
| pr_agregar_linea | Procedimiento | p_id_pedido IN NUMBER(8)<br>p_id_producto IN NUMBER(6)<br>p_cantidad IN NUMBER(3) DEFAULT 1 | Inserta 1 línea en detalle_pedido con el precio vigente | e_producto_agotado (tratada)<br>-20005, -20006, -20008 | pr_agregar_linea(p_id_pedido => 13, p_id_producto => 7);  (nombrada, usa el DEFAULT) |
| pr_avanzar_estado | Procedimiento | p_id_pedido IN NUMBER(8)<br>p_estado IN OUT VARCHAR2(15)<br>p_metodo_pago IN VARCHAR2(10) DEFAULT NULL | Actualiza pedido.estado y metodo_pago; devuelve en p_estado el estado guardado | -20003, -20004, -20005 | pr_avanzar_estado(p_id_pedido => 13, p_estado => v_estado_destino);  (nombrada) |
| pr_reponer_agotados | Procedimiento | p_cantidad_reposicion IN NUMBER(8,2) DEFAULT 10<br>p_repuestos OUT PLS_INTEGER | Actualiza la existencia de los ingredientes agotados; devuelve cuántos repuso | -20007 | pr_reponer_agotados(p_repuestos => v_cuantos_repuestos); |
| fn_total_pedido | Función | p_id_pedido IN NUMBER(8) | NUMBER: total del pedido; 0 si no tiene líneas; NULL si no existe | NO_DATA_FOUND controlada (RETURN NULL) | SELECT fn_total_pedido(ped.id_pedido) INTO v_total_cinco FROM pedido ped WHERE ped.id_pedido = 5;  (cláusula SELECT) |
| fn_se_puede_pedir | Función | p_id_producto IN NUMBER(6) | VARCHAR2: 'S' si se puede pedir; 'N' si no o si no existe | NO_DATA_FOUND controlada (RETURN 'N') | SELECT COUNT(*) INTO v_pedibles FROM producto pr WHERE fn_se_puede_pedir(pr.id_producto) = 'S';  (cláusula WHERE) |

**5.1 · ficha de cada subprograma: qué hace, qué recibe, qué devuelve o modifica y qué regla implementa**

pr_crear_pedido · R05 · Muñoz. Abre un pedido cuando el cliente escanea el QR. Recibe el código QR, una observación opcional (DEFAULT NULL) y devuelve por p_id_pedido (OUT) el número asignado. Busca la mesa con SELECT INTO: si el código no existe, trata NO_DATA_FOUND y la convierte en -20002; con IF rechaza la mesa INACTIVA (-20001). Inserta el pedido en estado RECIBIDO. No hace COMMIT: confirma quien lo llama.

pr_agregar_linea · R07 (y R05 para el producto) · Benavides. Agrega un plato a un pedido. Recibe el pedido, el producto y la cantidad (DEFAULT 1). Comprueba con IF que el pedido exista (-20005) y esté RECIBIDO (-20006), que el producto exista (-20008), y cuenta sus ingredientes agotados. Si el plato no está disponible o tiene un ingrediente agotado, levanta la excepción propia e_producto_agotado y la trata en su propio bloque: informa el rechazo y el pedido no cambia. Si todo está bien, inserta la línea con el precio vigente del producto, así el navegador nunca fija el precio (R01).

pr_avanzar_estado · R06 · Cabarcas. Avanza el pedido en el flujo de la cocina. Recibe el pedido, el estado al que se quiere pasar en p_estado (IN OUT) y el método de pago (DEFAULT NULL). Con CASE decide si el cambio está permitido según el estado actual; si no, -20003. Exige método de pago para PAGADO (-20004). Actualiza el pedido y devuelve en el mismo p_estado el estado que quedó guardado.

pr_reponer_agotados · R08 · Cabarcas. Repone de una vez todos los ingredientes en 0. Recibe la cantidad de reposición (DEFAULT 10) y devuelve en p_repuestos (OUT) cuántos repuso. Valida con IF que la cantidad sea positiva (-20007) y recorre con un ciclo FOR los ingredientes agotados, actualizando cada uno. Si no hay ninguno, informa que no hay nada que reponer.

fn_total_pedido · R01 · Muñoz. Calcula el total de un pedido sumando cantidad × precio_unitario. Recibe el número del pedido y devuelve NUMBER. Primero confirma que el pedido exista; si no, trata NO_DATA_FOUND y devuelve NULL, para distinguir un pedido inexistente de uno sin líneas (0). Solo consulta, por eso se usa en la cláusula SELECT.

fn_se_puede_pedir · R02 · Cabarcas. Dice si un plato se puede ofrecer en el menú QR. Recibe el producto y devuelve 'S' o 'N'. Con IF devuelve 'N' si el producto está marcado como no disponible o si tiene algún ingrediente con existencia 0; trata NO_DATA_FOUND devolviendo 'N' para un producto inexistente. Solo consulta, por eso se usa en la cláusula WHERE para filtrar el menú.

## 6 · Cursores y manejo de excepciones <small>(E2 · RA2 · 06_cursores.sql)</small>

| Cursor | Explícito o FOR | Qué recorre | Reporte que produce |
|---|---|---|---|
| c_cuenta_mesa | Explícito, con parámetro p_numero_mesa | JOIN de pedido, mesa, detalle_pedido y producto: las líneas de los pedidos de una mesa que no están PAGADO ni CANCELADO | Cuenta abierta de la mesa: cada plato con su subtotal, número de líneas (%ROWCOUNT) y total por cobrar (R09 · Benavides) |
| c_ventas_categoria | FOR | JOIN de pedido, detalle_pedido y producto: las líneas de los pedidos PAGADO, agrupadas por categoría | Ventas por sección del menú: pedidos, unidades y valor vendido, y el total general (R10 · Muñoz) |

| Excepción | Predefinida o del usuario | Dónde se lanza | Mensaje para el usuario |
|---|---|---|---|
| NO_DATA_FOUND | Predefinida | SELECT INTO sin filas en pr_crear_pedido, pr_agregar_linea, pr_avanzar_estado, fn_total_pedido y fn_se_puede_pedir | Se traduce: -20002, -20005 o -20008 en los procedimientos; NULL o 'N' en las funciones |
| e_producto_agotado | Del usuario, declarada con EXCEPTION y tratada en el mismo bloque | pr_agregar_linea, cuando el plato no está disponible o tiene un ingrediente agotado | Rechazado: <plato> no se puede pedir (no disponible o con ingrediente agotado). El pedido <n> no cambia. |
| -20001 | Del usuario, RAISE_APPLICATION_ERROR | pr_crear_pedido | La mesa <n> está fuera de servicio y no recibe pedidos. |
| -20002 | Del usuario, RAISE_APPLICATION_ERROR | pr_crear_pedido (desde NO_DATA_FOUND) | El código QR <código> no corresponde a ninguna mesa. |
| -20003 | Del usuario, RAISE_APPLICATION_ERROR | pr_avanzar_estado | El pedido <n> está <estado> y no puede pasar a <estado>. |
| -20004 | Del usuario, RAISE_APPLICATION_ERROR | pr_avanzar_estado | Para cobrar el pedido <n> indique el método de pago. |
| -20005 | Del usuario, RAISE_APPLICATION_ERROR | pr_agregar_linea y pr_avanzar_estado (desde NO_DATA_FOUND) | El pedido <n> no existe. |
| -20006 | Del usuario, RAISE_APPLICATION_ERROR | pr_agregar_linea | El pedido <n> está <estado>: solo se agregan platos a pedidos RECIBIDO. |
| -20007 | Del usuario, RAISE_APPLICATION_ERROR | pr_reponer_agotados | La cantidad de reposición debe ser mayor que cero. |
| -20008 | Del usuario, RAISE_APPLICATION_ERROR | pr_agregar_linea (desde NO_DATA_FOUND) | El producto <n> no existe en el menú. |

**6.1 · por qué se eligió cada cursor y cada excepción**

Cursor explícito c_cuenta_mesa. Se eligió explícito con OPEN, FETCH y CLOSE porque el reporte necesita leer %ROWCOUNT al terminar el recorrido para distinguir una mesa sin cuenta abierta (0 líneas) de una con consumo, y porque el mismo cursor se abre dos veces en el bloque con distinto parámetro (mesa 10 y mesa 1). El parámetro evita repetir la consulta para cada mesa.

Cursor FOR c_ventas_categoria. El reporte de ventas recorre todas las filas sin condiciones de salida especiales, así que el cursor FOR es la opción más corta y segura: abre, lee y cierra el cursor solo, incluso si ocurre un error dentro del ciclo.

NO_DATA_FOUND. Es la excepción que Oracle levanta cuando un SELECT INTO no encuentra filas. No se deja propagar con el mensaje genérico de Oracle: en los procedimientos se traduce a un error propio con un mensaje que entiende el personal, y en las funciones se convierte en un valor (NULL o 'N'), porque una función llamada desde SQL no debe romper la consulta completa por un dato inexistente.

RAISE_APPLICATION_ERROR (-20001 a -20008). Se usa cuando la operación no debe continuar: detiene el procedimiento, deshace la sentencia en curso y devuelve a quien llama (la página web o la cocina) un código y un mensaje propios. Cada código identifica una sola causa, de modo que la matriz de pruebas puede capturar cada uno con PRAGMA EXCEPTION_INIT.

e_producto_agotado. Que un plato esté agotado no es una falla del sistema sino una situación normal del servicio, por eso se declara como excepción propia y se trata dentro del mismo procedimiento: se informa el rechazo y el pedido queda igual, sin interrumpir al cliente con un error.

## 7 · Usuarios y permisos <small>(RA3 · 07_permisos.sql)</small>

No se diligencia: el enunciado de la Entrega 3 indica que la sección 7 no forma parte del manual y que 07_permisos.sql no se entrega; la numeración de los scripts se conserva.

## 8 · Paquete del negocio <small>(C2 · RA4 CE1 · CE3 · 08_paquete.sql)</small>

Cuadro del paquete pkg_qrfoodie: una fila por elemento. «Visibilidad» es pública (especificación) o privada (solo cuerpo).

| Elemento | Tipo | Visibilidad | Parámetros (modo y tipo) | Regla | Función en el negocio |
|---|---|---|---|---|---|
| c_max_cantidad_linea | constante | pública | – · PLS_INTEGER := 20 | R03 | Límite de unidades por línea; lo usan agregar_linea y la pantalla de la mesa. |
| total_pedido | función | pública | p_id_pedido IN NUMBER(8) · devuelve NUMBER | R01 | Total a cobrar: suma de cantidad × precio_unitario; 0 sin líneas; NULL si el pedido no existe. |
| se_puede_pedir | función | pública | p_id_producto IN NUMBER(6) · devuelve VARCHAR2 | R02 | 'S' si el plato está disponible y ninguno de sus ingredientes está agotado; si no, 'N'. |
| agregar_linea (1) | procedimiento | pública | p_id_pedido IN NUMBER(8)<br>p_id_producto IN NUMBER(6)<br>p_cantidad IN NUMBER(3) DEFAULT 1 | R07 · R03 · R02 | Agrega un plato al pedido por su código, con el precio vigente; suma al acumulado de la sesión. |
| agregar_linea (2) | procedimiento | pública | p_id_pedido IN NUMBER(8)<br>p_nombre_producto IN VARCHAR2(60)<br>p_cantidad IN NUMBER(3) DEFAULT 1 | R07 | Igual que la versión 1, pero con el nombre que el cliente ve en el menú; busca el código y llama a la versión 1. |
| importe_sesion | función | pública | – · devuelve NUMBER | R07 | Importe de las líneas agregadas en la sesión (lee g_importe_sesion). |
| reiniciar_sesion | procedimiento | pública | – | R07 | Pone en cero el acumulado al abrir caja o al empezar una prueba. |
| validar_pedido_abierto | procedimiento | privada | p_id_pedido IN NUMBER(8) | R07 | Rechaza un pedido que no existe (-20010) o que ya no está RECIBIDO (-20011). Lo usa agregar_linea. |
| g_importe_sesion · g_lineas_sesion | variable | privada | – · NUMBER y PLS_INTEGER, inician en 0 | R07 | Estado de la sesión: importe y número de líneas agregadas; cambian en cada llamada a agregar_linea. |

**Por qué cada elemento privado es privado y qué cambia si se modifica la especificación**

validar_pedido_abierto es privado porque es un paso interno de agregar_linea: no tiene sentido validar un pedido sin agregarle nada, y si estuviera en la especificación otros programas podrían depender de él y de sus códigos -20010 y -20011. Al estar solo en el cuerpo lo podemos cambiar (por ejemplo, aceptar también pedidos EN_PREPARACION) sin tocar a nadie más.

g_importe_sesion y g_lineas_sesion son privadas para que solo agregar_linea y reiniciar_sesion las cambien. Si estuvieran en la especificación, cualquier bloque podría escribir g_importe_sesion := 0 o un valor inventado y el acumulado de la caja dejaría de ser confiable; por eso se leen con importe_sesion.

Si se modifica la especificación (agregar, quitar o cambiar un subprograma público, la constante o un tipo de parámetro), Oracle marca como INVALID todo lo que usa el paquete y hay que recompilarlo. Si solo se modifica el cuerpo, la especificación sigue VALID y los programas que llaman al paquete no se enteran: por eso lo privado va en el cuerpo.

**E2 · SALIDA DE V1 Y V2; DEBAJO, EL ERROR DE V3**

```sql
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' FROM dual;
SELECT object_type, status FROM user_objects WHERE object_name = 'PKG_QRFOODIE';
SELECT procedure_name, overload FROM user_procedures WHERE object_name = 'PKG_QRFOODIE'
   AND procedure_name IS NOT NULL ORDER BY 1, 2;
BEGIN pkg_qrfoodie.validar_pedido_abierto(13); END;
-- salida observada
USER                          HORA_COLOMBIA
WKSP_UNIBARRANQUILLAQRFOODIE  04/12/2026 10:49:59 (America/Bogota)

-- V1
OBJECT_TYPE   STATUS
PACKAGE       VALID
PACKAGE BODY  VALID

-- V2
PROCEDURE_NAME    OVERLOAD
AGREGAR_LINEA     1
AGREGAR_LINEA     2
IMPORTE_SESION
REINICIAR_SESION
SE_PUEDE_PEDIR
TOTAL_PEDIDO

-- V3 · BEGIN pkg_qrfoodie.validar_pedido_abierto(13); END;
ORA-06550: line 2, column 16:
PLS-00302: component 'VALIDAR_PEDIDO_ABIERTO' must be declared
ORA-06550: line 2, column 3:
PL/SQL: Statement ignored
```

## 9 · Disparadores <small>(C3 · RA4 CE1 · CE2 · CE3 · 09_disparadores.sql)</small>

Cuadro de disparadores: una fila por disparador. «Función» es validación, mantenimiento o auditoría, con la regla del catálogo que implementa y por qué un CHECK no basta.

| Disparador | Tabla | Momento | Nivel | Evento | Función y regla |
|---|---|---|---|---|---|
| trg_pedido_validar | pedido | BEFORE | fila | INSERT OR UPDATE | Validación R06: compara :OLD.estado con :NEW.estado (RECIBIDO → EN_PREPARACION → ENTREGADO → PAGADO; CANCELADO solo antes de entregar); un CHECK solo ve el valor nuevo, no el anterior (-20020). Validación R05: consulta mesa y rechaza una mesa INACTIVA; un CHECK no puede leer otra tabla (-20021). Mantenimiento: metodo_pago en mayúsculas y sin espacios, observacion recortada y fecha_hora completada si llega vacía. |
| trg_pedido_auditar | pedido | AFTER | fila | INSERT OR UPDATE OR DELETE | Auditoría R11: una fila en auditoria por cada pedido insertado, cambiado o borrado, con INSERTING, UPDATING y DELETING. No consulta pedido: solo inserta en auditoria. |

| Columna de auditoría | Origen en el disparador |
|---|---|
| id_auditoria | GENERATED ALWAYS AS IDENTITY: lo pone Oracle, no el disparador |
| tabla | Constante 'PEDIDO' |
| operacion | INSERTING / UPDATING / DELETING → 'INSERT' / 'UPDATE' / 'DELETE' |
| clave | TO_CHAR(NVL(:NEW.id_pedido, :OLD.id_pedido)) |
| datos_antes · datos_despues | :OLD en UPDATE y DELETE · :NEW en INSERT y UPDATE; texto con mesa, estado, metodo_pago y observacion. En el INSERT datos_antes queda NULL y en el DELETE datos_despues queda NULL |
| usuario · fecha | USER · SYSTIMESTAMP (TIMESTAMP WITH TIME ZONE); se consulta con AT TIME ZONE 'America/Bogota' |

**E5 · SALIDA DE V8 (ANTES Y DESPUÉS DE DISABLE Y ENABLE)**

```sql
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' FROM dual;
SELECT trigger_name, trigger_type, triggering_event, status FROM user_triggers
  WHERE trigger_name LIKE 'TRG_PEDIDO%' ORDER BY trigger_name;
ALTER TRIGGER trg_pedido_validar DISABLE;  -- T05 otra vez: pasa (y se deshace con ROLLBACK)
ALTER TRIGGER trg_pedido_validar ENABLE;   -- T05 otra vez: ORA-20020
-- salida observada
TRIGGER_NAME        TRIGGER_TYPE     TRIGGERING_EVENT            STATUS
TRG_PEDIDO_AUDITAR  AFTER EACH ROW   INSERT OR UPDATE OR DELETE  ENABLED
TRG_PEDIDO_VALIDAR  BEFORE EACH ROW  INSERT OR UPDATE            ENABLED

Trigger TRG_PEDIDO_VALIDAR altered.          -- ALTER TRIGGER ... DISABLE
TRG_PEDIDO_VALIDAR  DISABLED
V8 · desactivado: filas actualizadas 1; pedido 1 quedó CANCELADO (se deshace con ROLLBACK)

Trigger TRG_PEDIDO_VALIDAR altered.          -- ALTER TRIGGER ... ENABLE
V8 · activado: ORA-20020: El pedido 1 está PAGADO y no puede pasar a CANCELADO.
ORA-06512: at "WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR", line 39
ORA-04088: error during execution of trigger 'WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR'
V8 · pedido 1 sigue PAGADO · auditoría: 7 filas

TRG_PEDIDO_AUDITAR  AFTER EACH ROW   INSERT OR UPDATE OR DELETE  ENABLED
TRG_PEDIDO_VALIDAR  BEFORE EACH ROW  INSERT OR UPDATE            ENABLED
```

## 10 · Pruebas <small>(C4 · RA4 CE2 · 10_pruebas.sql)</small>

Matriz de pruebas. El resultado esperado se calculó con 02_datos.sql antes de ejecutar y está escrito como comentario encima de cada bloque de 10_pruebas.sql. T01 a T03 terminan en ROLLBACK; T04 a T06 en COMMIT para que la auditoría quede consultable. Toda fila donde lo observado difiera se deja registrada con su explicación.

Ejecutado el 04/12/2026 a las 10:49 (hora de Colombia) en el workspace UNIBARRANQUILLA_QRFOODIE, usuario WKSP_UNIBARRANQUILLAQRFOODIE, desde Database Actions (SQL de REST: todo 10_pruebas.sql en una sola sesión). Oracle devuelve sus propios mensajes (ORA-06512, ORA-04088, PLS-00302) en inglés.

| Caso | Objeto probado | Entrada | Resultado esperado | Resultado observado | ¿Coincide? |
|---|---|---|---|---|---|
| T01 | pkg_qrfoodie: c_max_cantidad_linea, total_pedido, se_puede_pedir, agregar_linea (1) y (2), importe_sesion | pedido 5; producto 7; agregar_linea(13, 7) posicional; agregar_linea(p_id_pedido => 13, p_nombre_producto => 'Sweet Bacon', p_cantidad => 2) nombrada | 20 · 750000 · S · pedido 13, línea 3: 1 x Chuzo Especial Max Gordo's = 52000 · línea 4: 2 x Sweet Bacon = 84000 · el pedido 13 suma 194000 en 4 líneas · importe_sesion = 136000 | T01 · c_max_cantidad_linea = 20 · total_pedido(5) = 750000 · se_puede_pedir(7) = S · Pedido 13, línea 3: 1 x Chuzo Especial Max Gordo's a 52000 = 52000 (acumulado 52000) · línea 4: 2 x Sweet Bacon a 42000 = 84000 (acumulado 136000) · pedido 13 ahora suma 194000 en 4 líneas · importe_sesion = 136000 | Sí |
| T02 | Los mismos · caso límite | total_pedido(99); se_puede_pedir(9); agregar_linea con pedido 99, pedido 9, 'Bandeja Paisa', cantidad 21 y producto 9; cantidad 20 (frontera) | importe recién reiniciado 0 · NULL · N · ORA-20010 pedido 99 · ORA-20011 pedido 9 ENTREGADO · ORA-20012 Bandeja Paisa · ORA-20013 cantidad 21 · ORA-20014 Chuzo MaxPorky · 20 unidades sí: 1040000 | importe recién reiniciado = 0 · total_pedido(99) = NULL · se_puede_pedir(9) = N · ORA-20010: El pedido 99 no existe. · ORA-20011: El pedido 9 está ENTREGADO… · ORA-20012: El producto Bandeja Paisa no existe en el menú. · ORA-20013: La cantidad debe estar entre 1 y 20; se recibió 21. · ORA-20014: Chuzo MaxPorky no se puede pedir… · 20 x Chuzo Especial = 1040000; importe_sesion = 1040000 | Sí |
| T03 | agregar_linea y la variable g_importe_sesion (V4) | reiniciar_sesion; agregar_linea(14, 1) y ROLLBACK; en otro bloque, agregar_linea(14, 'Hamburguesa Gourmet', 2) | 0 al empezar · primera llamada 50000 · segunda llamada 126000 (50000 + 76000): parte del valor de la primera aunque hubo ROLLBACK | al empezar 0 · Pedido 14, línea 2: 1 x Papa-Com Especial = 50000 · primera llamada 50000 · Pedido 14, línea 2: 2 x Hamburguesa Gourmet = 76000 (acumulado 126000) · segunda llamada 126000 | Sí |
| T04 | trg_pedido_validar y trg_pedido_auditar (V5) | UPDATE pedido 9: ENTREGADO → PAGADO con metodo_pago '  nequi ' | 1 fila · pedido 9 PAGADO con metodo_pago NEQUI · auditoría 0 → 1 (1 fila nueva por 1 fila afectada) | auditoría antes 0 · filas actualizadas 1 · pedido 9: estado PAGADO, metodo_pago NEQUI · auditoría después 1 (1 fila nueva por 1 fila afectada) | Sí |
| T05 | trg_pedido_validar · caso límite (V6) | UPDATE de los pedidos 13 y 1 a CANCELADO; INSERT del pedido 17 en la mesa 15 | ORA-20020: El pedido 1 está PAGADO y no puede pasar a CANCELADO, seguido de ORA-06512 y ORA-04088 con TRG_PEDIDO_VALIDAR · pedido 1 sigue PAGADO y 13 sigue RECIBIDO (se deshizo toda la sentencia) · ORA-20021 mesa 15 · 0 pedidos en la mesa 15 · auditoría 1 → 1 | auditoría antes 1 · ORA-20020: El pedido 1 está PAGADO y no puede pasar a CANCELADO. ORA-06512: at "WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR", line 39 · ORA-04088: error during execution of trigger 'WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR' · pedido 1 sigue PAGADO; pedido 13 sigue RECIBIDO · ORA-20021: La mesa 15 está fuera de servicio… (seguido de ORA-06512 línea 25 y ORA-04088) · pedidos en la mesa 15: 0 · auditoría después 1 (sin filas nuevas) | Sí (ver nota) |
| T06 | trg_pedido_auditar (V7) | INSERT del pedido 16 (mesa 3, '  Sin hielo  ', sin fecha_hora); UPDATE de observacion en los pedidos RECIBIDO; DELETE del pedido 16 | INSERT 1 fila (fecha completada, 'Sin hielo') · UPDATE 4 filas (13, 14, 15 y 16) · DELETE 1 fila · auditoría 1 → 2 → 6 → 7: 6 nuevas = 1 + 4 + 1 · la fila del DELETE con datos_antes lleno y datos_despues NULL | auditoría antes 1 · INSERT: 1 fila, pedido 16 RECIBIDO, observacion 'Sin hielo', fecha_hora completada: S · auditoría 2 (1 nueva) · UPDATE: 4 filas · auditoría 6 (4 nuevas) · DELETE: 1 fila · auditoría 7 (1 nueva) · filas nuevas en T06: 6 = 1 + 4 + 1 · fila del DELETE: datos_antes lleno = S, datos_despues NULL = S | Sí |
| V1 · V2 · V3 | pkg_qrfoodie en el diccionario | user_objects, user_procedures y llamada al privado | PACKAGE VALID y PACKAGE BODY VALID · AGREGAR_LINEA 1 y 2, IMPORTE_SESION, REINICIAR_SESION, SE_PUEDE_PEDIR, TOTAL_PEDIDO; VALIDAR_PEDIDO_ABIERTO no aparece · PLS-00302 con 'VALIDAR_PEDIDO_ABIERTO' | PACKAGE VALID · PACKAGE BODY VALID · AGREGAR_LINEA 1 · AGREGAR_LINEA 2 · IMPORTE_SESION · REINICIAR_SESION · SE_PUEDE_PEDIR · TOTAL_PEDIDO (sin VALIDAR_PEDIDO_ABIERTO) · ORA-06550: line 2, column 16: PLS-00302: component 'VALIDAR_PEDIDO_ABIERTO' must be declared | Sí |
| V8 | user_triggers, DISABLE y ENABLE | consulta; DISABLE; el caso de T05 con el pedido 1; ENABLE; otra vez | Los dos ENABLED · desactivado: 1 fila, pedido 1 CANCELADO (ROLLBACK) · activado: ORA-20020, pedido 1 sigue PAGADO, auditoría 7 | TRG_PEDIDO_AUDITAR AFTER EACH ROW INSERT OR UPDATE OR DELETE ENABLED · TRG_PEDIDO_VALIDAR BEFORE EACH ROW INSERT OR UPDATE ENABLED · tras DISABLE: DISABLED; filas actualizadas 1, pedido 1 quedó CANCELADO (ROLLBACK) · tras ENABLE: ORA-20020 (con ORA-06512 y ORA-04088), pedido 1 sigue PAGADO, auditoría 7 filas · los dos ENABLED | Sí |

Nota sobre T05. En el caso de la mesa 15 el bloque imprime SQLERRM, y como el error sale de un disparador, Oracle agrega al mensaje ORA-06512 (línea 25 de trg_pedido_validar) y ORA-04088. El resultado esperado solo anotaba la primera línea (ORA-20021). La regla se cumplió igual: el pedido no se insertó y la auditoría no cambió.

**E3 · SALIDA (V4 A V7)**

```sql
-- salida de DBMS_OUTPUT de 10_pruebas.sql (T01 a T06)
T01 · c_max_cantidad_linea = 20
T01 · total_pedido(5) = 750000
T01 · se_puede_pedir(7) = S
Pedido 13, línea 3: 1 x Chuzo Especial Max Gordo's a 52000 = 52000 · acumulado de la sesión: 52000 en 1 línea(s)
Pedido 13, línea 4: 2 x Sweet Bacon a 42000 = 84000 · acumulado de la sesión: 136000 en 2 línea(s)
T01 · pedido 13 ahora suma 194000 en 4 líneas
T01 · importe_sesion = 136000
T02 · importe_sesion recién reiniciado = 0
T02 · total_pedido(99) = NULL
T02 · se_puede_pedir(9) = N
T02 · ORA-20010: El pedido 99 no existe.
T02 · ORA-20011: El pedido 9 está ENTREGADO: solo se agregan platos a pedidos RECIBIDO.
T02 · ORA-20012: El producto Bandeja Paisa no existe en el menú.
T02 · ORA-20013: La cantidad debe estar entre 1 y 20; se recibió 21.
T02 · ORA-20014: Chuzo MaxPorky no se puede pedir: no está disponible o tiene un ingrediente agotado.
Pedido 13, línea 3: 20 x Chuzo Especial Max Gordo's a 52000 = 1040000 · acumulado de la sesión: 1040000 en 1 línea(s)
T02 · frontera: 20 unidades sí se aceptan; importe_sesion = 1040000
T03 · al empezar: importe_sesion = 0
Pedido 14, línea 2: 1 x Papa-Com Especial a 50000 = 50000 · acumulado de la sesión: 50000 en 1 línea(s)
T03 · primera llamada: importe_sesion = 50000
Pedido 14, línea 2: 2 x Hamburguesa Gourmet a 38000 = 76000 · acumulado de la sesión: 126000 en 2 línea(s)
T03 · segunda llamada: importe_sesion = 126000 (50000 + 76000)
T04 · auditoría antes: 0
T04 · filas actualizadas: 1
T04 · pedido 9: estado PAGADO, metodo_pago NEQUI
T04 · auditoría después: 1 (1 fila nueva por 1 fila afectada)
T05 · auditoría antes: 1
T05 · ORA-20020: El pedido 1 está PAGADO y no puede pasar a CANCELADO.
ORA-06512: at "WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR", line 39
ORA-04088: error during execution of trigger 'WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR'
T05 · pedido 1 sigue PAGADO; pedido 13 sigue RECIBIDO
T05 · ORA-20021: La mesa 15 está fuera de servicio y no recibe pedidos.
ORA-06512: at "WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR", line 25
ORA-04088: error during execution of trigger 'WKSP_UNIBARRANQUILLAQRFOODIE.TRG_PEDIDO_VALIDAR'
T05 · pedidos en la mesa 15: 0
T05 · auditoría después: 1 (sin filas nuevas)
T06 · auditoría antes: 1
T06 · INSERT: 1 fila · pedido 16 RECIBIDO, observacion 'Sin hielo', fecha_hora completada: S
T06 · auditoría tras el INSERT: 2 (1 nueva)
T06 · UPDATE: 4 filas
T06 · auditoría tras el UPDATE: 6 (4 nuevas)
T06 · DELETE: 1 fila
T06 · auditoría tras el DELETE: 7 (1 nueva)
T06 · filas nuevas en T06: 6 = 1 + 4 + 1
T06 · fila del DELETE: datos_antes lleno = S, datos_despues NULL = S
```

**E4 · AUDITORÍA DESPUÉS DE T04 A T06**

```sql
SELECT operacion, clave, datos_antes, datos_despues, usuario,
       fecha AT TIME ZONE 'America/Bogota' AS fecha_col
  FROM auditoria ORDER BY id_auditoria;
-- salida observada
ID OPERACION CLAVE DATOS_ANTES / DATOS_DESPUES
1  UPDATE    9     mesa=6; estado=ENTREGADO; metodo_pago=; observacion=
                  mesa=6; estado=PAGADO; metodo_pago=NEQUI; observacion=
2  INSERT    16    (null)
                  mesa=3; estado=RECIBIDO; metodo_pago=; observacion=Sin hielo
3  UPDATE    13    mesa=11; estado=RECIBIDO; metodo_pago=; observacion=
                  mesa=11; estado=RECIBIDO; metodo_pago=; observacion=Cliente esperando
4  UPDATE    14    mesa=12; estado=RECIBIDO; metodo_pago=; observacion=
                  mesa=12; estado=RECIBIDO; metodo_pago=; observacion=Cliente esperando
5  UPDATE    15    mesa=14; estado=RECIBIDO; metodo_pago=; observacion=
                  mesa=14; estado=RECIBIDO; metodo_pago=; observacion=Cliente esperando
6  UPDATE    16    mesa=3; estado=RECIBIDO; metodo_pago=; observacion=Sin hielo
                  mesa=3; estado=RECIBIDO; metodo_pago=; observacion=Cliente esperando
7  DELETE    16    mesa=3; estado=RECIBIDO; metodo_pago=; observacion=Cliente esperando
                  (null)
USUARIO: WKSP_UNIBARRANQUILLAQRFOODIE en las 7 filas
FECHA_COL: 04/12/2026 entre 10:49:59,224 y 10:49:59,304 (America/Bogota)
```

## 11 · Instalación y ejecución en limpio <small>(C1)</small>

En SQL Workshop > SQL Scripts se ejecuta 00_limpiar.sql y después 01 a 10, en ese orden, en el mismo workspace. 07_permisos.sql no se entrega.

| Script | Objetos que crea o borra | Resultado en SQL Scripts |
|---|---|---|
| 00_limpiar.sql | Borra los disparadores trg_pedido_auditar y trg_pedido_validar, el paquete pkg_qrfoodie, los 6 subprogramas de E2 y las 7 tablas (auditoria y las 6 de E1) | ORA-04080, ORA-04043 y ORA-00942 esperados la primera vez |
| 01 a 06 | 01: 6 tablas. 02: 15 mesas, 22 productos, 20 ingredientes, 120 filas de producto_ingrediente, 15 pedidos y 28 líneas, con COMMIT. 03: bloques R01 y R02. 04: 4 procedimientos y T01 a T15. 05: 2 funciones y T16 a T20. 06: 2 cursores, T21 a T23 | Sin errores; los ORA-2000x que aparecen son casos límite atrapados por los bloques de prueba |
| 08_paquete.sql | Especificación y cuerpo de pkg_qrfoodie | Paquete y cuerpo del paquete compilados |
| 09_disparadores.sql | Tabla auditoria; disparadores trg_pedido_validar y trg_pedido_auditar | Tabla creada y 2 disparadores compilados |
| 10_pruebas.sql | No crea objetos. Deja confirmados (COMMIT) los cambios de T04 a T06 y 7 filas en auditoria | Salida de T01 a T06 y V1 a V8; el único error sin atrapar es PLS-00302 de V3, que es el esperado |

> **EVIDENCIA · INSERTE AQUÍ LA CAPTURA** · E1 · Resultados de SQL Scripts con los once scripts ejecutados en orden, con workspace y usuario visibles.
>
> Administrar resultados de SQL Scripts, 05/12/2026: E3_00_limpiar.sql, 01_esquema.sql, E3_02_datos.sql, 03, 04, 05, 06, 08, 09 y 10_pruebas.sql, todos «Completado», con el usuario y el workspace unibarranquilla_qrfoodie abajo. En APEX ya existían 00_limpiar.sql y 02_datos.sql de la Entrega 2, por eso las versiones nuevas se subieron como E3_00_limpiar.sql y E3_02_datos.sql (mismo contenido que el ZIP). Resultados: 00 procesa 16 sentencias (10 ORA-04080/04043/00942 esperados porque no existían), 01 6/6, 02 221/221, 03 2/2, 04 18/18, 05 7/7, 06 2/2, 08 2/2, 09 3/3 y 10 20 con un solo error: PLS-00302 de V3, el esperado.

![Resultados de SQL Scripts](img/e1_sqlscripts.png)

| Observación de la Entrega 2 | Corrección o justificación | Script |
|---|---|---|
| [completar] Observación del docente a la Entrega 2, si la hubo | [completar] | [completar] |
| 02_datos.sql: al ejecutarlo en SQL Scripts, 5 INSERT con un comentario al final de la línea (después del punto y coma) fallaron con ORA-03405 y arrastraron 34 errores de llave foránea (216 sentencias, 39 con error) | Se pasó cada comentario a su propia línea, encima del INSERT. Con ese cambio el script procesa 221 sentencias sin errores. Los datos no cambian | 02_datos.sql |
| Encabezados de los scripts con «Grupo N» | Se pone el número del grupo en todos los encabezados | 00 a 10 |
| 00_limpiar.sql debe crecer con los objetos de cada entrega | Se agregan DROP TRIGGER, DROP PACKAGE y DROP TABLE auditoria, antes de las tablas de E1 | 00_limpiar.sql |

## 12 · Evidencia en línea y portabilidad <small>(C6 · RA4 CE2 · postgres/)</small>

> **EVIDENCIA · INSERTE AQUÍ LA CAPTURA** · Manual publicado en GitHub Pages, con la URL completa (https://<usuario>.github.io/com32-gNN/) en la barra de direcciones.
>
> [Insertar la captura del manual abierto en una ventana privada]

El disparador de validación trg_pedido_validar se portó a PostgreSQL en la carpeta postgres/: 01_mesa_pedido.sql crea mesa y pedido con sus filas de 02_datos.sql, 09_disparador_validar.sql crea la función y el disparador, y 10_prueba_v9.sql repite el caso de T05. Lo que cambió:

| Concepto | Oracle (09_disparadores.sql) | PostgreSQL (postgres/) |
|---|---|---|
| Dónde va el código | dentro del CREATE TRIGGER | función fn_pedido_validar() RETURNS trigger; el disparador solo la llama con EXECUTE FUNCTION |
| Fila nueva y anterior | :NEW / :OLD | NEW / OLD |
| Saber la operación | INSERTING, UPDATING, DELETING | TG_OP = 'INSERT', 'UPDATE' o 'DELETE' |
| Rechazar | RAISE_APPLICATION_ERROR(-20020, …) | RAISE EXCEPTION '…' USING ERRCODE = 'P0001' (con HINT que indica el código de Oracle) |
| Qué devuelve el BEFORE | Nada: se modifica :NEW y Oracle usa esa fila | RETURN NEW (si devolviera NULL, la fila se omite sin error) |
| SELECT INTO sin filas | Levanta NO_DATA_FOUND | Deja las variables en NULL (salvo con STRICT) |
| Hora del servidor | SYSDATE | localtimestamp |
| Tipos | NUMBER(n), VARCHAR2(n), DATE | numeric(n), varchar(n), timestamp |

**E6 · OPCIONAL**

```sql
-- E6 · salida del caso de T05 en PostgreSQL (SQLSTATE P0001)
-- postgres/01_mesa_pedido.sql, 09_disparador_validar.sql y 10_prueba_v9.sql (partes 1 a 3)
-- [pegar aquí la salida real del SQL Editor de Supabase o del laboratorio NestJS]
```

## 13 · Participación y fuentes <small>(C5)</small>

| Integrante | Usuario GitHub | Scripts y secciones a cargo | Enlace a 1 o 2 commits |
|---|---|---|---|
| Muñoz Acuña Briyit Paola | [completar] | 08_paquete.sql: especificación, total_pedido (R01), importe_sesion, reiniciar_sesion y la variable de estado (P3); T01 y T03 de 10_pruebas.sql. Secciones 8 y 13 | [completar] |
| Cabarcas Montes Fredys Enrique | [completar] | 09_disparadores.sql: trg_pedido_validar (R06, R05 y mantenimiento); se_puede_pedir (R02) del paquete; postgres/ (V9); T05 y V8. Secciones 9 y 12 | [completar] |
| Benavides García Samuel Andrés | [completar] | 08_paquete.sql: agregar_linea con sus dos versiones, validar_pedido_abierto y c_max_cantidad_linea (R07, R03); 09_disparadores.sql: tabla auditoria y trg_pedido_auditar (R11); 00_limpiar.sql ampliado; T02, T04 y T06. Secciones 10, 11 y 14 | [completar] |

Fuentes consultadas: las de las entregas 1 y 2 (secciones 1 a 6) y las oficiales de Oracle PL/SQL, PostgreSQL y GitHub de esta entrega.

| Fuente | Enlace | Qué respalda |
|---|---|---|
| Radio Nacional de Colombia. Barranquilla: planes, restaurantes y comidas. | https://radionacional.co/cultura/gastronomia/barranquilla-planes-restaurantes-y-comidas | Que Max Gordo's es un restaurante real y conocido de comida rápida en Barranquilla (1.1) |
| Gutiérrez Fernández, E. J., Bonfante Vega, S., Silva Alvarado, R. D. y Carrillo Rojas, J. L. (2020). Análisis de líneas de espera en el proceso de entrega de pedidos de un restaurante en la ciudad de Barranquilla. Universidad Simón Bolívar. | https://bonga.unisimon.edu.co/handle/20.500.12442/7015 | Demoras y quejas por la atención en restaurantes de Barranquilla (1.3) |
| Oracle. Oracle Database Concepts 19c, capítulo «Data Integrity». | https://docs.oracle.com/en/database/oracle/oracle-database/19/cncpt/data-integrity.html | Implementar las reglas de negocio con restricciones de integridad (1.3 y 3) |
| Max Gordo's. Menú digital publicado por el restaurante. | Nombre de algunos de sus productos de las secciones Papa-Com, Pataconazos, Chuzos Desgranados, Salchipapas y Hamburguesas | Nombres, categorías, ingredientes y precios cargados en 02_datos.sql |
| Oracle. Oracle Database PL/SQL Language Reference 23ai, «Subprogram Parameters». | https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/subprogram-parameters.html | Modos IN, OUT e IN OUT, valores DEFAULT y notación posicional y nombrada (sección 5) |
| Oracle. Oracle Database PL/SQL Language Reference 23ai, «PL/SQL Error Handling». | https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/plsql-error-handling.html | Excepciones predefinidas, propias, RAISE_APPLICATION_ERROR y PRAGMA EXCEPTION_INIT (sección 6) |
| Oracle. Oracle Database PL/SQL Language Reference 23ai, «Processing Query Result Sets». | https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/processing-query-result-sets.html | Cursores explícitos con OPEN, FETCH y CLOSE, parámetros de cursor y cursor FOR (sección 6) |
| Oracle. Oracle Database PL/SQL Language Reference 23ai, «PL/SQL Packages». | https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/plsql-packages.html | Especificación y cuerpo, elementos públicos y privados, estado del paquete en la sesión y sobrecarga (sección 8) |
| Oracle. Oracle Database PL/SQL Language Reference 23ai, «DML Triggers». | https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/dml-triggers.html | BEFORE y AFTER por fila, :NEW y :OLD, predicados INSERTING, UPDATING y DELETING (sección 9) |
| Oracle. Oracle Database PL/SQL Language Reference 23ai, «Trigger Restrictions». | https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/trigger-restrictions.html | Restricción de tabla mutante: por qué ningún disparador por fila consulta pedido (sección 9) |
| Oracle. Oracle Database PL/SQL Language Reference 23ai, «PL/SQL Error Handling». | https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/plsql-error-handling.html | RAISE_APPLICATION_ERROR, PRAGMA EXCEPTION_INIT y DBMS_UTILITY.FORMAT_ERROR_STACK (secciones 8 a 10) |
| PostgreSQL Global Development Group. Documentación de PostgreSQL, «Trigger Functions» (PL/pgSQL). | https://www.postgresql.org/docs/17/plpgsql-trigger.html | NEW, OLD, TG_OP y RETURN NEW en el disparador portado (sección 12) |
| PostgreSQL Global Development Group. Documentación de PostgreSQL, «Errors and Messages» (PL/pgSQL). | https://www.postgresql.org/docs/16/plpgsql-errors-and-messages.html | RAISE EXCEPTION con ERRCODE P0001 y HINT (sección 12) |
| GitHub. GitHub Docs, «Configuring a publishing source for your GitHub Pages site». | https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site | Publicar el manual desde la rama main (sección 12) |

**Uso de ia: qué se pidió, a qué herramienta y qué verificó el grupo**

Entrega 1: se usó Claude (Anthropic) como apoyo para identificar las entidades fuertes y débiles del modelo y la búsqueda de citas para la problemática.

Entrega 2: se usó Claude (Anthropic) para proponer las reglas R07 a R10, redactar los subprogramas de 04_procedimientos.sql y 05_funciones.sql, los cursores de 06_cursores.sql y los casos de prueba, calcular los resultados esperados con 02_datos.sql antes de ejecutar, completar 02_datos.sql y elaborar un borrador de las secciones 3, 5, 6 y 11. Con autorización del grupo, Claude ejecutó 00 a 06 en el workspace del grupo y tomó las capturas.

Entrega 3: se usó Claude (Anthropic) para diseñar y redactar 08_paquete.sql, 09_disparadores.sql, 10_pruebas.sql y la carpeta postgres/, calcular los resultados esperados con 02_datos.sql antes de ejecutar, probar el disparador portado en PostgreSQL (PGlite) y redactar un borrador de las secciones 8 a 14, del README.md y del index.md.

Con autorización del grupo, Claude ejecutó 08, 09 y 10_pruebas.sql en el workspace del grupo desde el navegador (Database Actions) y copió a la matriz y a los recuadros E2 a E5 la salida observada.

El grupo revisó el código y los textos, ejecutó 00 a 10 en orden en SQL Scripts, tomó las capturas, publicó el repositorio y el manual en GitHub Pages y revisó las fuentes citadas.

## 14 · Limitaciones <small>(F)</small>

**Lo que no se completó, su causa técnica y el siguiente paso (50 a 100 palabras)**

La auditoría solo cubre pedido; detalle_pedido e ingrediente también cambian y no quedan registrados. El paquete repite la lógica de fn_total_pedido y fn_se_puede_pedir de la Entrega 2 porque esas funciones siguen en 05 para no romper sus pruebas; el siguiente paso es que 04 y 05 llamen al paquete. A PostgreSQL solo se portaron mesa, pedido y el disparador de validación, no el paquete, porque PostgreSQL no tiene paquetes y habría que repartirlo en un esquema con funciones.

Institución Universitaria de Barranquilla · COM32 Programación en Base de Datos · Proyecto integrador · Documento del proyecto · 2026-III
