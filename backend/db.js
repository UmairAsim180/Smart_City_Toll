require('dotenv').config();
const mysql = require('mysql2/promise');

// One shared pool of connections to MySQL.
const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 5,
  dateStrings: true,
  allowPublicKeyRetrieval:
    process.env.DB_HOST === 'localhost' || process.env.DB_HOST === '127.0.0.1'
});

module.exports = pool;
