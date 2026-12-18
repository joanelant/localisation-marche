// Tests d'intégration : démarrent l'API sur une base MySQL de test dédiée.
// Prérequis : un serveur MySQL et un utilisateur ayant le droit de créer la base
// `localisation_marche_test` (voir README).
import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';

process.env.DB_NAME = 'localisation_marche_test';
process.env.JWT_SECRET = 'secret-de-test';

const { initDatabase } = await import('../database/init.js');
const { createApp } = await import('../src/app.js');
const { pool } = await import('../src/db.js');

let server;
let base;

async function api(path, { method = 'GET', token, body } = {}) {
  const res = await fetch(base + path, {
    method,
    headers: {
      ...(body ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  return { status: res.status, body: text ? JSON.parse(text) : null };
}

async function login(email, password) {
  const { body } = await api('/api/auth/login', { method: 'POST', body: { email, password } });
  return body.token;
}

const ETOILE = { lat: 6.3727, lng: 2.4088 };

describe('API', () => {
  before(async () => {
    await initDatabase({ database: process.env.DB_NAME, log: () => {} });
    server = createApp().listen(0);
    await new Promise((r) => server.once('listening', r));
    base = `http://127.0.0.1:${server.address().port}`;
  });

  after(async () => {
    server?.close();
    await pool.end();
  });

  it('GET /api/health', async () => {
    const { status, body } = await api('/api/health');
    assert.equal(status, 200);
    assert.equal(body.database, 'ok');
  });

  it('GET /api/products?q= filtre par nom', async () => {
    const { body } = await api('/api/products?q=sardine');
    assert.equal(body.length, 1);
    assert.equal(body[0].name, 'Boîte de sardines');
    assert.equal(body[0].category.name, 'Conserves');
  });

  it('GET /api/shops trie par distance', async () => {
    const { body } = await api(`/api/shops?lat=${ETOILE.lat}&lng=${ETOILE.lng}`);
    assert.equal(body.length, 14);
    assert.equal(body[0].name, 'Supermarché Étoile');
    assert.ok(body.every((s, i) => i === 0 || body[i - 1].distanceKm <= s.distanceKm));
  });

  it('GET /api/shops/:id renvoie le stock, 404 sinon', async () => {
    const ok = await api('/api/shops/1');
    assert.equal(ok.status, 200);
    assert.ok(ok.body.stocks.length > 0);
    const missing = await api('/api/shops/999');
    assert.equal(missing.status, 404);
    assert.equal(missing.body.error.code, 'NOT_FOUND');
  });

  it('GET /api/search : 5 sardines depuis l’Étoile Rouge → pas le plus proche', async () => {
    const [{ id }] = (await api('/api/products?q=sardine')).body;
    const { status, body } = await api(
      `/api/search?productId=${id}&quantity=5&lat=${ETOILE.lat}&lng=${ETOILE.lng}`,
    );
    assert.equal(status, 200);
    assert.equal(body.recommended.shop.name, 'Marché Gbégamey');
    assert.equal(body.recommended.stock, 12);
    const etoile = body.results.find((r) => r.shop.name === 'Supermarché Étoile');
    assert.equal(etoile.sufficient, false);
    assert.equal(etoile.missing, 3);
    assert.ok(etoile.distanceKm < body.recommended.distanceKm);
  });

  it('GET /api/search valide ses paramètres', async () => {
    const { status, body } = await api('/api/search?productId=1&quantity=0&lat=6.37&lng=2.40');
    assert.equal(status, 400);
    assert.match(body.error.message, /quantity/);
  });

  it('POST /api/auth/login refuse un mauvais mot de passe', async () => {
    const { status } = await api('/api/auth/login', {
      method: 'POST',
      body: { email: 'etoile@marche.bj', password: 'faux' },
    });
    assert.equal(status, 401);
  });

  it('les routes commerçant exigent un jeton', async () => {
    const { status } = await api('/api/merchant/shops');
    assert.equal(status, 401);
  });

  it('un commerçant met à jour son stock et la recherche en tient compte', async () => {
    const token = await login('etoile@marche.bj', 'marchand123');
    const shops = (await api('/api/merchant/shops', { token })).body;
    assert.deepEqual(shops.map((s) => s.name), ['Supermarché Étoile']);
    const [{ id: productId }] = (await api('/api/products?q=sardine')).body;

    const put = await api(`/api/merchant/shops/${shops[0].id}/stocks/${productId}`, {
      method: 'PUT', token, body: { quantity: 30, price: 375 },
    });
    assert.equal(put.status, 200);
    assert.equal(put.body.quantity, 30);

    const search = await api(
      `/api/search?productId=${productId}&quantity=5&lat=${ETOILE.lat}&lng=${ETOILE.lng}`,
    );
    assert.equal(search.body.recommended.shop.name, 'Supermarché Étoile');
  });

  it('un commerçant ne peut pas modifier le commerce d’un autre', async () => {
    const token = await login('etoile@marche.bj', 'marchand123');
    const { status, body } = await api('/api/merchant/shops/1/stocks/1', {
      method: 'PUT', token, body: { quantity: 1, price: 100 },
    });
    assert.equal(status, 403);
    assert.equal(body.error.code, 'FORBIDDEN');
  });

  it('l’administrateur voit tous les commerces et les statistiques', async () => {
    const token = await login('admin@marche.bj', 'admin123');
    assert.equal((await api('/api/merchant/shops', { token })).body.length, 14);
    const stats = await api('/api/merchant/stats', { token });
    assert.equal(stats.status, 200);
    assert.equal(stats.body[0].productName, 'Boîte de sardines');
  });
});
