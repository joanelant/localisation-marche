import mysql from 'mysql2/promise';
import { config } from './config.js';

/** Pool de connexions MySQL partagé par toute l'API. */
export const pool = mysql.createPool({
  host: config.db.host,
  port: config.db.port,
  user: config.db.user,
  password: config.db.password,
  database: config.db.database,
  waitForConnections: true,
  connectionLimit: 10,
  decimalNumbers: true,
  charset: 'utf8mb4',
});
