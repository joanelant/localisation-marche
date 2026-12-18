// Crée le schéma et insère les données de démonstration.
// Usage : npm run db:init   (lit la configuration dans .env)
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import bcrypt from 'bcryptjs';
import mysql from 'mysql2/promise';
import { config } from '../src/config.js';
import * as data from './seed-data.js';

const here = path.dirname(fileURLToPath(import.meta.url));

export async function initDatabase({ database = config.db.database, log = console.log } = {}) {
  let schema = await fs.readFile(path.join(here, 'schema.sql'), 'utf8');
  schema = schema.replaceAll('localisation_marche', database);

  const conn = await mysql.createConnection({
    host: config.db.host,
    port: config.db.port,
    user: config.db.user,
    password: config.db.password,
    multipleStatements: true,
    charset: 'utf8mb4',
  });

  try {
    await conn.query(schema);
    await conn.query(`USE \`${database}\``);

    const userIds = {};
    for (const u of data.users) {
      const hash = await bcrypt.hash(u.password, 10);
      const [r] = await conn.execute(
        'INSERT INTO users (name, email, password_hash, role) VALUES (?, ?, ?, ?)',
        [u.name, u.email, hash, u.role],
      );
      userIds[u.key] = r.insertId;
    }

    const categoryIds = {};
    for (const name of data.categories) {
      const [r] = await conn.execute('INSERT INTO categories (name) VALUES (?)', [name]);
      categoryIds[name] = r.insertId;
    }

    const productIds = {};
    for (const [name, unit, category] of data.products) {
      const [r] = await conn.execute(
        'INSERT INTO products (name, unit, category_id) VALUES (?, ?, ?)',
        [name, unit, categoryIds[category]],
      );
      productIds[name] = r.insertId;
    }

    const shopIds = {};
    for (const [name, type, address, district, lat, lng, phone, hours, owner] of data.shops) {
      const [r] = await conn.execute(
        `INSERT INTO shops (name, type, address, district, latitude, longitude, phone, opening_hours, owner_id)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [name, type, address, district, lat, lng, phone, hours, owner ? userIds[owner] : null],
      );
      shopIds[name] = r.insertId;
    }

    const random = data.seededRandom(2026);
    let stockRows = 0;
    for (const [shopName, type] of data.shops) {
      for (const [productName, , , basePrice] of data.products) {
        const forced = data.forcedStocks[productName]?.[shopName];
        const available = forced !== undefined || random() < (type === 'supermarche' ? 0.8 : 0.7);
        if (!available) continue;
        const quantity = forced ?? Math.floor(random() * 60);
        // Les marchés sont un peu moins chers que les supermarchés.
        const factor = (type === 'marche' ? 0.92 : 1.05) + (random() - 0.5) * 0.12;
        const price = Math.round((basePrice * factor) / 25) * 25;
        await conn.execute(
          'INSERT INTO stocks (shop_id, product_id, quantity, price) VALUES (?, ?, ?, ?)',
          [shopIds[shopName], productIds[productName], quantity, price],
        );
        stockRows++;
      }
    }

    log(`Base « ${database} » prête : ${data.users.length} utilisateurs, ${data.shops.length} commerces, `
      + `${data.products.length} produits, ${stockRows} lignes de stock.`);
  } finally {
    await conn.end();
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  initDatabase().catch((err) => {
    console.error('Échec de l’initialisation :', err.message);
    process.exit(1);
  });
}
