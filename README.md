# com32-gNN · Max Gordo's · QRFoodie

Proyecto integrador de COM32 Programación en Base de Datos (2026-III), Institución Universitaria de Barranquilla.
Docente: Kevin Erney De Alba Pomárico.

QRFoodie lleva los pedidos de Max Gordo's, un restaurante de comidas rápidas de Barranquilla, a un código QR por mesa.
La base de datos guarda las mesas, el menú, los ingredientes, los pedidos y sus líneas. Las reglas del negocio viven
en Oracle: restricciones (E1), subprogramas y cursores (E2), y un paquete y disparadores (E3).

- Manual técnico publicado: `https://<usuario>.github.io/com32-gNN/` (es el `index.md` de este repositorio)
- Integrantes: Muñoz Acuña Briyit Paola · Cabarcas Montes Fredys Enrique · Benavides García Samuel Andrés

## Orden de ejecución en Oracle APEX

En **SQL Workshop > SQL Scripts**, en el mismo workspace y en este orden:

| Orden | Script | Qué hace |
|---|---|---|
| 1 | `scripts/00_limpiar.sql` | Borra disparadores, paquete, subprogramas y tablas. La primera vez salen ORA-04080, ORA-04043 y ORA-00942: son esperados |
| 2 | `scripts/01_esquema.sql` | Crea las 6 tablas con PK, FK, UNIQUE, CHECK y DEFAULT |
| 3 | `scripts/02_datos.sql` | Carga los datos de prueba y hace COMMIT |
| 4 | `scripts/03_validaciones.sql` | Bloques anónimos de R01 y R02 |
| 5 | `scripts/04_procedimientos.sql` | 4 procedimientos y sus pruebas (terminan en ROLLBACK) |
| 6 | `scripts/05_funciones.sql` | 2 funciones y sus pruebas |
| 7 | `scripts/06_cursores.sql` | Cursor explícito y cursor FOR |
| 8 | `scripts/08_paquete.sql` | Paquete `pkg_qrfoodie` (especificación y cuerpo) |
| 9 | `scripts/09_disparadores.sql` | Tabla `auditoria` y disparadores `trg_pedido_validar` y `trg_pedido_auditar` |
| 10 | `scripts/10_pruebas.sql` | Casos T01 a T06 y verificaciones V1 a V8; el error PLS-00302 del final (V3) es el esperado |

`07_permisos.sql` no forma parte de la entrega; la numeración se conserva.
`10_pruebas.sql` se ejecuta una sola vez después de 00 a 09 (T04 a T06 hacen COMMIT). Para repetirlo, ejecutar otra vez 00 a 10.

## PostgreSQL (portabilidad, opcional)

En el SQL Editor de Supabase o en el laboratorio NestJS con PGlite:

1. `postgres/01_mesa_pedido.sql`: tablas `mesa` y `pedido` con sus filas de `02_datos.sql`
2. `postgres/09_disparador_validar.sql`: función `fn_pedido_validar()` y disparador `trg_pedido_validar`
3. `postgres/10_prueba_v9.sql`: el caso de T05 (V9), por partes

## Estructura

```
index.md            manual técnico (GitHub Pages)
README.md           este archivo
_config.yml         tema de GitHub Pages
img/                imágenes del manual
scripts/            00 a 06 y 08 a 10 (los mismos del ZIP entregado)
postgres/           disparador de validación portado a PostgreSQL
```

El repositorio no contiene contraseñas, claves de Supabase ni cadenas de conexión.
