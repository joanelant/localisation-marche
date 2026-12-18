import { Router } from 'express';
import { pool } from '../db.js';
import { badRequest, forbidden, notFound, number } from '../errors.js';
import { requireAuth } from '../middleware/auth.js';
import { SHOP_COLUMNS, toShop } from '../services/shops.js';

/** Espace commerçant : toutes les routes exigent un jeton JWT. */
export const merchantRouter = Router();
merchantRouter.use('/merchant', requireAuth);

/** Vérifie que l'utilisateur gère ce commerce (l'administrateur gère tout). */
async function loadOwnedShop(user, shopId) {
  const [rows] = await pool.query(`SELECT ${SHOP_COLUMNS}, s.owner_id FROM shops s WHERE s.id = ?`, [shopId]);
  if (!rows.length) throw notFound(`Commerce ${shopId} introuvable.`);
  if (user.role !== 'admin' && rows[0].owner_id !== user.id) {
    throw forbidden('Vous ne gérez pas ce commerce.');
  }
  return toShop(rows[0]);
}

async function readStocks(shopId) {
  const [rows] = await pool.query(
    `SELECT p.id, p.name, p.unit, c.name AS category, st.quantity, st.price, st.updated_at
     FROM stocks st JOIN products p ON p.id = st.product_id JOIN categories c ON c.id = p.category_id
     WHERE st.shop_id = ? ORDER BY p.name`,
    [shopId],
  );
  return rows.map((s) => ({
    productId: s.id,
    productName: s.name,
    unit: s.unit,
    category: s.category,
    quantity: s.quantity,
    price: s.price,
    updatedAt: s.updated_at,
  }));
}

/** GET /api/merchant/shops — les commerces gérés par l'utilisateur connecté. */
merchantRouter.get('/merchant/shops', async (req, res) => {
  const isAdmin = req.user.role === 'admin';
  const [rows] = await pool.query(
    `SELECT ${SHOP_COLUMNS},
            (SELECT COUNT(*) FROM stocks st WHERE st.shop_id = s.id) AS product_count,
            (SELECT COUNT(*) FROM stocks st WHERE st.shop_id = s.id AND st.quantity = 0) AS out_of_stock
     FROM shops s ${isAdmin ? '' : 'WHERE s.owner_id = ?'} ORDER BY s.name`,
    isAdmin ? [] : [req.user.id],
  );
  res.json(rows.map((r) => ({
    ...toShop(r),
    productCount: r.product_count,
    outOfStockCount: r.out_of_stock,
  })));
});

/** GET /api/merchant/shops/:shopId/stocks */
merchantRouter.get('/merchant/shops/:shopId/stocks', async (req, res) => {
  const shopId = number(req.params.shopId, 'shopId', { min: 1, integer: true });
  const shop = await loadOwnedShop(req.user, shopId);
  res.json({ shop, stocks: await readStocks(shopId) });
});

/**
 * PUT /api/merchant/shops/:shopId/stocks/:productId { quantity, price }
 * Crée ou met à jour la ligne de stock (les clients voient le changement immédiatement).
 */
merchantRouter.put('/merchant/shops/:shopId/stocks/:productId', async (req, res) => {
  const shopId = number(req.params.shopId, 'shopId', { min: 1, integer: true });
  const productId = number(req.params.productId, 'productId', { min: 1, integer: true });
  const body = req.body ?? {};
  const quantity = number(body.quantity, 'quantity', { min: 0, max: 1_000_000, integer: true });
  const price = number(body.price, 'price', { min: 1, max: 10_000_000, integer: true });

  await loadOwnedShop(req.user, shopId);
  const [products] = await pool.query('SELECT id FROM products WHERE id = ?', [productId]);
  if (!products.length) throw badRequest(`Produit ${productId} inconnu.`);

  const [result] = await pool.query(
    `INSERT INTO stocks (shop_id, product_id, quantity, price) VALUES (?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE quantity = VALUES(quantity), price = VALUES(price)`,
    [shopId, productId, quantity, price],
  );
  const stock = (await readStocks(shopId)).find((s) => s.productId === productId);
  // affectedRows vaut 1 pour une création, 2 pour une mise à jour.
  res.status(result.affectedRows === 1 ? 201 : 200).json(stock);
});

/** DELETE /api/merchant/shops/:shopId/stocks/:productId — le commerce ne vend plus ce produit. */
merchantRouter.delete('/merchant/shops/:shopId/stocks/:productId', async (req, res) => {
  const shopId = number(req.params.shopId, 'shopId', { min: 1, integer: true });
  const productId = number(req.params.productId, 'productId', { min: 1, integer: true });
  await loadOwnedShop(req.user, shopId);
  const [result] = await pool.query(
    'DELETE FROM stocks WHERE shop_id = ? AND product_id = ?',
    [shopId, productId],
  );
  if (!result.affectedRows) throw notFound('Ce produit n’est pas référencé dans ce commerce.');
  res.status(204).end();
});

/** GET /api/merchant/stats — produits les plus recherchés (pour aider à réapprovisionner). */
merchantRouter.get('/merchant/stats', async (_req, res) => {
  const [rows] = await pool.query(`
    SELECT p.id, p.name, COUNT(*) AS searches, SUM(l.recommended_shop_id IS NULL) AS unmet
    FROM search_logs l JOIN products p ON p.id = l.product_id
    GROUP BY p.id ORDER BY searches DESC LIMIT 10`);
  res.json(rows.map((r) => ({
    productId: r.id,
    productName: r.name,
    searches: r.searches,
    unmetSearches: Number(r.unmet),
  })));
});
