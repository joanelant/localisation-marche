import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import cors from 'cors';
import express from 'express';
import swaggerUi from 'swagger-ui-express';
import YAML from 'yaml';
import { pool } from './db.js';
import { HttpError } from './errors.js';
import { authRouter } from './routes/auth.js';
import { catalogRouter } from './routes/catalog.js';
import { merchantRouter } from './routes/merchant.js';
import { searchRouter } from './routes/search.js';
import { shopsRouter } from './routes/shops.js';

const here = path.dirname(fileURLToPath(import.meta.url));
const openapi = YAML.parse(fs.readFileSync(path.join(here, '..', 'openapi.yaml'), 'utf8'));

export function createApp() {
  const app = express();
  app.use(cors());
  app.use(express.json());

  app.get('/', (_req, res) => res.redirect('/api-docs'));
  app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(openapi, {
    customSiteTitle: 'API Localisation de marché',
  }));
  app.get('/openapi.json', (_req, res) => res.json(openapi));

  app.get('/api/health', async (_req, res) => {
    await pool.query('SELECT 1');
    res.json({ status: 'ok', database: 'ok' });
  });

  app.use('/api', catalogRouter, shopsRouter, searchRouter, authRouter, merchantRouter);

  app.use((_req, _res, next) => next(new HttpError(404, 'NOT_FOUND', 'Route inconnue.')));

  // Format d'erreur unique : { error: { code, message } }
  // eslint-disable-next-line no-unused-vars
  app.use((err, _req, res, _next) => {
    if (err instanceof HttpError) {
      return res.status(err.status).json({ error: { code: err.code, message: err.message } });
    }
    if (err.type === 'entity.parse.failed') {
      return res.status(400).json({ error: { code: 'BAD_REQUEST', message: 'Corps JSON invalide.' } });
    }
    if (err.code === 'ECONNREFUSED' || err.code === 'ER_ACCESS_DENIED_ERROR' || err.code === 'ER_BAD_DB_ERROR') {
      console.error('Base de données injoignable :', err.message);
      return res.status(503).json({ error: { code: 'DATABASE_UNAVAILABLE', message: 'Base de données injoignable.' } });
    }
    console.error(err);
    return res.status(500).json({ error: { code: 'INTERNAL_ERROR', message: 'Erreur interne du serveur.' } });
  });

  return app;
}
