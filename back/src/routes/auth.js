import { Router } from 'express';
import bcrypt from 'bcryptjs';
import { pool } from '../db.js';
import { badRequest, unauthorized } from '../errors.js';
import { requireAuth, signToken } from '../middleware/auth.js';

export const authRouter = Router();

/** POST /api/auth/login { email, password } → { token, user } */
authRouter.post('/auth/login', async (req, res) => {
  const { email, password } = req.body ?? {};
  if (typeof email !== 'string' || typeof password !== 'string' || !email || !password) {
    throw badRequest('Champs « email » et « password » obligatoires.');
  }
  const [rows] = await pool.query(
    'SELECT id, name, email, password_hash, role FROM users WHERE email = ?',
    [email.trim().toLowerCase()],
  );
  const user = rows[0];
  if (!user || !(await bcrypt.compare(password, user.password_hash))) {
    throw unauthorized('E-mail ou mot de passe incorrect.');
  }
  res.json({
    token: signToken(user),
    user: { id: user.id, name: user.name, email: user.email, role: user.role },
  });
});

/** GET /api/auth/me — l'utilisateur connecté. */
authRouter.get('/auth/me', requireAuth, async (req, res) => {
  const [rows] = await pool.query('SELECT id, name, email, role FROM users WHERE id = ?', [req.user.id]);
  if (!rows.length) throw unauthorized('Compte supprimé.');
  res.json(rows[0]);
});
