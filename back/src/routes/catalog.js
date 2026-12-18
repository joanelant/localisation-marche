import { Router } from 'express';
import { pool } from '../db.js';
import { notFound, number } from '../errors.js';

export const catalogRouter = Router();

const toProduct = (r) => ({
  id: r.id,
  name: r.name,
  unit: r.unit,
  category: { id: r.category_id, name: r.category_name },
  shopCount: r.shop_count,
  totalStock: Number(r.total_stock ?? 0),
});

const PRODUCT_SELECT = `
  SELECT p.id, p.name, p.unit, p.category_id, c.name AS category_name,
         COUNT(CASE WHEN st.quantity > 0 THEN 1 END) AS shop_count,
         COALESCE(SUM(st.quantity), 0) AS total_stock
  FROM products p
  JOIN categories c ON c.id = p.category_id
  LEFT JOIN stocks st ON st.product_id = p.id`;

/** GET /api/categories — toutes les catégories avec leur nombre de produits. */
catalogRouter.get('/categories', async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT c.id, c.name, COUNT(p.id) AS product_count
    FROM categories c LEFT JOIN products p ON p.category_id = c.id
    GROUP BY c.id ORDER BY c.name`);
  res.json(rows.map((r) => ({ id: r.id, name: r.name, productCount: r.product_count })));
});

/** GET /api/products?q=sard&categoryId=1 — catalogue filtrable (autocomplétion). */
catalogRouter.get('/products', async (req, res) => {
  const categoryId = number(req.query.categoryId, 'categoryId', { required: false, min: 1, integer: true });
  const q = typeof req.query.q === 'string' ? req.query.q.trim() : '';
  const where = [];
  const params = [];
  if (q) {
    where.push('p.name LIKE ?');
    params.push(`%${q}%`);
  }
  if (categoryId) {
    where.push('p.category_id = ?');
    params.push(categoryId);
  }
  const [rows] = await pool.query(
    `${PRODUCT_SELECT} ${where.length ? `WHERE ${where.join(' AND ')}` : ''}
     GROUP BY p.id ORDER BY p.name`,
    params,
  );
  res.json(rows.map(toProduct));
});

/** GET /api/products/:id */
catalogRouter.get('/products/:id', async (req, res) => {
  const id = number(req.params.id, 'id', { min: 1, integer: true });
  const [rows] = await pool.query(`${PRODUCT_SELECT} WHERE p.id = ? GROUP BY p.id`, [id]);
  if (!rows.length) throw notFound(`Produit ${id} introuvable.`);
  res.json(toProduct(rows[0]));
});
