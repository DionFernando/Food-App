const bcrypt = require('bcryptjs');
const { getPool } = require('../config/db');

const EMAIL_PATTERN = /^\S+@\S+\.\S+$/;

const validate = ({ name, email, password }) => {
  const errors = [];
  const cleanName = name ? String(name).trim() : '';
  if (!cleanName) errors.push('Name is required');
  else if (cleanName.length > 50) errors.push('Name must be 50 characters or fewer');
  if (!email || !EMAIL_PATTERN.test(String(email).trim())) errors.push('Please enter a valid email');
  if (!password || String(password).length < 6) errors.push('Password must be at least 6 characters');
  return errors;
};

const findByEmail = async (email) => {
  const [rows] = await getPool().query('SELECT * FROM users WHERE email = ?', [
    String(email).toLowerCase().trim(),
  ]);
  return rows[0] || null;
};

const findById = async (id) => {
  const [rows] = await getPool().query(
    'SELECT id, name, email, created_at FROM users WHERE id = ?',
    [id]
  );
  return rows[0] || null;
};

const create = async ({ name, email, password }) => {
  const hash = await bcrypt.hash(password, 10); 
  const now = new Date();
  const cleanName = String(name).trim();
  const cleanEmail = String(email).toLowerCase().trim();
  const [result] = await getPool().query(
    'INSERT INTO users (name, email, password, created_at, updated_at) VALUES (?, ?, ?, ?, ?)',
    [cleanName, cleanEmail, hash, now, now]
  );
  return { id: result.insertId, name: cleanName, email: cleanEmail };
};

const matchPassword = (plain, hash) => bcrypt.compare(plain, hash);

const toApi = (user) => ({ id: user.id, name: user.name, email: user.email });

module.exports = { validate, findByEmail, findById, create, matchPassword, toApi };
