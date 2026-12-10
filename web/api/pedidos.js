import { neon } from '@neondatabase/serverless';

const SERVICIOS = ['LOCAL', 'LLEVAR', 'DOMICILIO'];
const PAGOS = ['EFECTIVO', 'TARJETA', 'NEQUI', 'DAVIPLATA'];

export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Método no permitido.' });
  try {
    const b = typeof req.body === 'string' ? JSON.parse(req.body) : req.body || {};
    const servicio = String(b.servicio || '').toUpperCase();
    const pago = String(b.pago || '').toUpperCase();
    const nombre = String(b.nombre || '').trim().slice(0, 80);
    const direccion = String(b.direccion || '').trim().slice(0, 200);
    const obs = String(b.obs || '').trim().slice(0, 200) || null;
    const items = Array.isArray(b.items) ? b.items : [];

    if (!SERVICIOS.includes(servicio)) return res.status(400).json({ error: 'Tipo de servicio no válido.' });
    if (!PAGOS.includes(pago)) return res.status(400).json({ error: 'Método de pago no válido.' });
    if (!nombre) return res.status(400).json({ error: 'Falta el nombre.' });
    if (servicio === 'DOMICILIO' && !direccion) return res.status(400).json({ error: 'Falta la dirección.' });
    if (!items.length || items.length > 30) return res.status(400).json({ error: 'El pedido está vacío.' });

    const detalle = items.map((it, i) => ({
      linea: i + 1,
      id_producto: Number(it.id_producto),
      cantidad: Number(it.cantidad),
    }));
    if (detalle.some(d => !Number.isInteger(d.id_producto) || !Number.isInteger(d.cantidad) || d.cantidad < 1 || d.cantidad > 20))
      return res.status(400).json({ error: 'Hay productos o cantidades no válidos.' });

    const sql = neon(process.env.DATABASE_URL);
    const json = JSON.stringify(detalle);

    let idMesa = null;
    if (servicio === 'LOCAL') {
      idMesa = Number(b.mesa);
      const m = await sql`SELECT id_mesa FROM mesa WHERE numero = ${idMesa} AND estado = 'ACTIVA'`;
      if (!m.length) return res.status(400).json({ error: 'Esa mesa no existe o está fuera de servicio.' });
      idMesa = m[0].id_mesa;
    }

    // Los precios se leen de la base de datos, nunca del navegador.
    const ok = await sql`
      SELECT count(*)::int AS n
      FROM jsonb_to_recordset(${json}::jsonb) AS d(linea int, id_producto int, cantidad int)
      JOIN producto p ON p.id_producto = d.id_producto AND p.disponible = 'S'`;
    if (ok[0].n !== detalle.length) return res.status(400).json({ error: 'Un producto ya no está disponible.' });

    const r = await sql`
      WITH p AS (
        INSERT INTO pedido (id_mesa, estado, metodo_pago, observacion, tipo_servicio, cliente_nombre, direccion)
        VALUES (${idMesa}, 'RECIBIDO', ${pago}, ${obs}, ${servicio}, ${nombre}, ${servicio === 'DOMICILIO' ? direccion : null})
        RETURNING id_pedido
      )
      INSERT INTO detalle_pedido (id_pedido, linea, id_producto, cantidad, precio_unitario)
      SELECT p.id_pedido, d.linea, d.id_producto, d.cantidad, pr.precio
      FROM p
      CROSS JOIN jsonb_to_recordset(${json}::jsonb) AS d(linea int, id_producto int, cantidad int)
      JOIN producto pr ON pr.id_producto = d.id_producto
      RETURNING id_pedido`;
    res.status(201).json({ id_pedido: r[0].id_pedido });
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: 'No pudimos guardar el pedido. Inténtalo de nuevo.' });
  }
}
