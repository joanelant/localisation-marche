import { Router } from 'express';
import { pool } from '../db.js';
import { badRequest, notFound, number, position } from '../errors.js';
import { SHOP_COLUMNS, toShop } from '../services/shops.js';

export const shopsRouter = Router();

/** GET /api/shops?lat=&lng=&type=marche — tous les commerces, triés par distance si position fournie. */
shopsRouter.get('/shops', async (req, res) => {
  const origin = position(req.query, { required: false });
  const { type } = req.query;
  if (type && !['marche', 'supermarche'].includes(type)) {
    throw badRequest('Le paramètre « type » vaut « marche » ou « supermarche ».');
  }
  const [rows] = await pool.query(
    `SELECT ${SHOP_COLUMNS} FROM shops s ${type ? 'WHERE s.type = ?' : ''} ORDER BY s.name`,
    type ? [type] : [],
  );
  const shops = rows.map((r) => toShop(r, origin));
  if (origin) shops.sort((a, b) => a.distanceKm - b.distanceKm);
  res.json(shops);
});

/** GET /api/shops/:id?lat=&lng= — détail d'un commerce et de tout son stock. */
shopsRouter.get('/shops/:id', async (req, res) => {
  const id = number(req.params.id, 'id', { min: 1, integer: true });
  const origin = position(req.query, { required: false });
  const [rows] = await pool.query(`SELECT ${SHOP_COLUMNS} FROM shops s WHERE s.id = ?`, [id]);
  if (!rows.length) throw notFound(`Commerce ${id} introuvable.`);

  const [stocks] = await pool.query(
    `SELECT p.id, p.name, p.unit, c.name AS category, st.quantity, st.price, st.updated_at
     FROM stocks st
     JOIN products p ON p.id = st.product_id
     JOIN categories c ON c.id = p.category_id
     WHERE st.shop_id = ? ORDER BY c.name, p.name`,
    [id],
  );

  res.json({
    ...toShop(rows[0], origin),
    stocks: stocks.map((s) => ({
      productId: s.id,
      productName: s.name,
      unit: s.unit,
      category: s.category,
      quantity: s.quantity,
      price: s.price,
      updatedAt: s.updated_at,
    })),
  });
});
