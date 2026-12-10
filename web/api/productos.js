import { neon } from '@neondatabase/serverless';

export default async function handler(req, res) {
  try {
    const sql = neon(process.env.DATABASE_URL);
    const rows = await sql`
      SELECT id_producto, nombre, categoria, precio, destacado, disponible
      FROM producto ORDER BY id_producto`;
    res.setHeader('Cache-Control', 's-maxage=30, stale-while-revalidate=60');
    res.status(200).json(rows);
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: 'No pudimos cargar el menú.' });
  }
}
