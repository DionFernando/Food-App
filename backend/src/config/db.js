const mysql = require('mysql2/promise');

let pool;

const connectionSettings = () => ({
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT) || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
});

const TABLES = [
  `CREATE TABLE IF NOT EXISTS users (
     id INT AUTO_INCREMENT PRIMARY KEY,
     name VARCHAR(50) NOT NULL,
     email VARCHAR(255) NOT NULL UNIQUE,
     password VARCHAR(255) NOT NULL,
     created_at DATETIME(3) NOT NULL,
     updated_at DATETIME(3) NOT NULL
   ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4`,
  `CREATE TABLE IF NOT EXISTS pantry_items (
     id INT AUTO_INCREMENT PRIMARY KEY,
     client_id VARCHAR(64) NOT NULL,
     user_id INT NOT NULL,
     name VARCHAR(60) NOT NULL,
     category VARCHAR(30) NOT NULL DEFAULT 'Other',
     quantity DECIMAL(10,2) NOT NULL,
     unit VARCHAR(10) NOT NULL DEFAULT 'pcs',
     location VARCHAR(10) NOT NULL DEFAULT 'Pantry',
     expiry_date DATE NOT NULL,
     notes VARCHAR(200) NOT NULL DEFAULT '',
     created_at DATETIME(3) NOT NULL,
     updated_at DATETIME(3) NOT NULL,
     UNIQUE KEY uq_user_client (user_id, client_id),
     CONSTRAINT fk_items_user FOREIGN KEY (user_id)
       REFERENCES users(id) ON DELETE CASCADE
   ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4`,
];

const connectDB = async () => {
  const dbName = process.env.DB_NAME || 'food_app';
  try {
    const conn = await mysql.createConnection(connectionSettings());
    await conn.query(
      `CREATE DATABASE IF NOT EXISTS \`${dbName}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`
    );
    await conn.end();

    pool = mysql.createPool({
      ...connectionSettings(),
      database: dbName,
      waitForConnections: true,
      connectionLimit: 10,
      timezone: 'Z',          
      dateStrings: ['DATE'], 
      decimalNumbers: true,  
    });

    for (const sql of TABLES) await pool.query(sql);

    console.log(`MySQL connected (database: ${dbName})`);
  } catch (err) {
    console.error('MySQL connection failed:', err.message);
    process.exit(1); 
  }
};

const getPool = () => {
  if (!pool) throw new Error('Database not initialised');
  return pool;
};

module.exports = { connectDB, getPool };
