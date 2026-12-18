const { getPool } = require('../config/db');

const CATEGORIES = [
  'Dairy', 'Meat & Fish', 'Vegetables', 'Fruits', 'Grains & Bakery',
  'Spices', 'Beverages', 'Snacks', 'Other',
];
const UNITS = ['pcs', 'g', 'kg', 'ml', 'l', 'pack'];
const LOCATIONS = ['Fridge', 'Freezer', 'Pantry'];

const COLUMNS = {
  name: 'name',
  category: 'category',
  quantity: 'quantity',
  unit: 'unit',
  location: 'location',
  expiryDate: 'expiry_date',
  notes: 'notes',
};

const validate = (body = {}, { partial = false } = {}) => {
  const errors = [];
  const data = {};
  const has = (key) => body[key] !== undefined && body[key] !== null;

  if (has('name')) {
    const name = String(body.name).trim();
    if (!name) errors.push('Item name is required');
    else if (name.length > 60) errors.push('Name must be 60 characters or fewer');
    else data.name = name;
  } else if (!partial) errors.push('Item name is required');

  if (has('category')) {
    if (!CATEGORIES.includes(body.category)) errors.push('Invalid category');
    else data.category = body.category;
  }

  if (has('quantity')) {
    const quantity = Number(body.quantity);
    if (!Number.isFinite(quantity)) errors.push('Quantity must be a number');
    else if (quantity < 0) errors.push('Quantity cannot be negative');
    else if (quantity > 99999999) errors.push('Quantity is too large');
    else data.quantity = quantity;
  } else if (!partial) errors.push('Quantity is required');

  if (has('unit')) {
    if (!UNITS.includes(body.unit)) errors.push('Invalid unit');
    else data.unit = body.unit;
  }

  if (has('location')) {
    if (!LOCATIONS.includes(body.location)) errors.push('Invalid storage location');
    else data.location = body.location;
  }

  if (has('expiryDate')) {
    const date = new Date(body.expiryDate);
    if (Number.isNaN(date.getTime())) errors.push('Invalid expiry date');
    else data.expiryDate = date.toISOString().slice(0, 10); 
  } else if (!partial) errors.push('Expiry date is required');

  if (has('notes')) {
    const notes = String(body.notes).trim();
    if (notes.length > 200) errors.push('Notes must be 200 characters or fewer');
    else data.notes = notes;
  }

  return { errors, data };
};

const escapeLike = (text) => String(text).replace(/[\\%_]/g, '\\$&');

const findAll = async (userId, { search, category, location } = {}) => {
  let sql = 'SELECT * FROM pantry_items WHERE user_id = ?';
  const params = [userId];

  if (search) {
    sql += ' AND name LIKE ?';
    params.push(`%${escapeLike(search)}%`);
  }
  if (category) {
    sql += ' AND category = ?';
    params.push(category);
  }
  if (location) {
    sql += ' AND location = ?';
    params.push(location);
  }
  sql += ' ORDER BY expiry_date ASC, name ASC';

  const [rows] = await getPool().query(sql, params);
  return rows;
};

const findOne = async (userId, clientId) => {
  const [rows] = await getPool().query(
    'SELECT * FROM pantry_items WHERE user_id = ? AND client_id = ?',
    [userId, clientId]
  );
  return rows[0] || null;
};

const create = async (userId, clientId, data) => {
  const now = new Date();
  const item = { category: 'Other', unit: 'pcs', location: 'Pantry', notes: '', ...data };
  await getPool().query(
    `INSERT INTO pantry_items
       (client_id, user_id, name, category, quantity, unit, location, expiry_date, notes, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      clientId, userId, item.name, item.category, item.quantity, item.unit,
      item.location, item.expiryDate, item.notes, now, now,
    ]
  );
  return findOne(userId, clientId);
};

const update = async (userId, clientId, data) => {
  const sets = [];
  const params = [];
  for (const [field, column] of Object.entries(COLUMNS)) {
    if (data[field] !== undefined) {
      sets.push(`${column} = ?`);
      params.push(data[field]);
    }
  }
  sets.push('updated_at = ?');
  params.push(new Date(), userId, clientId);

  await getPool().query(
    `UPDATE pantry_items SET ${sets.join(', ')} WHERE user_id = ? AND client_id = ?`,
    params
  );
  return findOne(userId, clientId);
};

const remove = async (userId, clientId) => {
  const [result] = await getPool().query(
    'DELETE FROM pantry_items WHERE user_id = ? AND client_id = ?',
    [userId, clientId]
  );
  return result.affectedRows > 0;
};

const toApi = (row) => ({
  id: row.client_id,
  name: row.name,
  category: row.category,
  quantity: Number(row.quantity),
  unit: row.unit,
  location: row.location,
  expiryDate: row.expiry_date,
  notes: row.notes || '',
  createdAt: new Date(row.created_at).toISOString(),
  updatedAt: new Date(row.updated_at).toISOString(),
});

module.exports = {
  CATEGORIES, UNITS, LOCATIONS,
  validate, findAll, findOne, create, update, remove, toApi,
};
