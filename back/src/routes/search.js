import { Router } from 'express';
import { pool } from '../db.js';
import { notFound, number, position } from '../errors.js';
import { recommend } from '../services/recommendation.js';
import { SHOP_COLUMNS, toShop } from '../services/shops.js';

export const searchRouter = Router();

/**
 * GET /api/search?productId=1&quantity=5&lat=6.37&lng=2.40&radiusKm=10
 *
 * 1. lit le produit ;
 * 2. lit tous les commerces qui le référencent, avec leur stock et leur prix ;
 * 3. calcule la distance de chacun depuis la position de l'utilisateur ;
 * 4. garde ceux qui sont dans le rayon et applique la règle de recommandation ;
 * 5. enregistre la recherche dans l'historique.
 */
searchRouter.get('/search', async (req, res) => {
  const productId = number(req.query.productId, 'productId', { min: 1, integer: true });
  const quantity = number(req.query.quantity, 'quantity', { min: 1, max: 10000, integer: true });
  const origin = position(req.query);
  const radiusKm = number(req.query.radiusKm, 'radiusKm', { required: false, min: 0.1, max: 100 }) ?? 15;

  const [products] = await pool.query(
    'SELECT p.id, p.name, p.unit FROM products p WHERE p.id = ?',
    [productId],
  );
  if (!products.length) throw notFound(`Produit ${productId} introuvable.`);
  const product = products[0];

  const [rows] = await pool.query(
    `SELECT ${SHOP_COLUMNS}, st.quantity AS stock, st.price, st.updated_at
     FROM stocks st JOIN shops s ON s.id = st.shop_id
     WHERE st.product_id = ?`,
    [productId],
  );

  const shopsById = new Map();
  const offers = [];
  for (const row of rows) {
    const shop = toShop(row, origin);
    if (shop.distanceKm > radiusKm) continue;
    shopsById.set(shop.id, shop);
    offers.push({
      shopId: shop.id,
      distanceKm: shop.distanceKm,
      stock: row.stock,
      price: row.price,
      updatedAt: row.updated_at,
    });
  }

  const { recommended, results, combination } = recommend(offers, quantity);
  const withShop = (offer) => {
    const { shopId, ...rest } = offer;
    return { shop: shopsById.get(shopId), ...rest };
  };

  await pool.query(
    `INSERT INTO search_logs (product_id, quantity, latitude, longitude, recommended_shop_id)
     VALUES (?, ?, ?, ?, ?)`,
    [productId, quantity, origin.lat, origin.lng, recommended?.shopId ?? null],
  );

  res.json({
    product,
    quantity,
    origin,
    radiusKm,
    recommended: recommended ? withShop(recommended) : null,
    results: results.map(withShop),
    combination: combination && {
      ...combination,
      parts: combination.parts.map(withShop),
    },
  });
});
