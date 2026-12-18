const PantryItem = require('../models/PantryItem');

const EXPIRING_SOON_DAYS = 3;
const DAY_MS = 24 * 60 * 60 * 1000;

const toDateString = (d) =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

const badRequest = (res, errors) =>
  res.status(400).json({ success: false, message: errors.join(', ') });

const notFound = (res) => res.status(404).json({ success: false, message: 'Item not found' });

exports.getItems = async (req, res, next) => {
  try {
    const { search, category, location } = req.query;
    const rows = await PantryItem.findAll(req.user.id, { search, category, location });
    res.json({ success: true, count: rows.length, items: rows.map(PantryItem.toApi) });
  } catch (err) {
    next(err);
  }
};

exports.getSummary = async (req, res, next) => {
  try {
    const rows = await PantryItem.findAll(req.user.id);
    const today = toDateString(new Date());
    const soonLimit = toDateString(new Date(Date.now() + EXPIRING_SOON_DAYS * DAY_MS));

    const summary = { total: rows.length, expired: 0, expiringSoon: 0, fresh: 0, byCategory: {} };
    rows.forEach((r) => {
      if (r.expiry_date < today) summary.expired++;
      else if (r.expiry_date <= soonLimit) summary.expiringSoon++;
      else summary.fresh++;
      summary.byCategory[r.category] = (summary.byCategory[r.category] || 0) + 1;
    });

    res.json({ success: true, summary });
  } catch (err) {
    next(err);
  }
};

exports.getItem = async (req, res, next) => {
  try {
    const row = await PantryItem.findOne(req.user.id, req.params.id);
    if (!row) return notFound(res);
    res.json({ success: true, item: PantryItem.toApi(row) });
  } catch (err) {
    next(err);
  }
};

exports.createItem = async (req, res, next) => {
  try {
    const clientId = req.body && req.body.id ? String(req.body.id) : '';
    if (!clientId || clientId.length > 64) {
      return res.status(400).json({ success: false, message: 'Item id (UUID) is required' });
    }

    const existing = await PantryItem.findOne(req.user.id, clientId);
    if (existing) return res.status(200).json({ success: true, item: PantryItem.toApi(existing) });

    const { errors, data } = PantryItem.validate(req.body);
    if (errors.length) return badRequest(res, errors);

    const row = await PantryItem.create(req.user.id, clientId, data);
    res.status(201).json({ success: true, item: PantryItem.toApi(row) });
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      const row = await PantryItem.findOne(req.user.id, String(req.body.id));
      if (row) return res.status(200).json({ success: true, item: PantryItem.toApi(row) });
    }
    next(err);
  }
};

exports.updateItem = async (req, res, next) => {
  try {
    const row = await PantryItem.findOne(req.user.id, req.params.id);
    if (!row) return notFound(res);

    const { lastSyncedAt } = req.body || {};
    if (lastSyncedAt && new Date(row.updated_at) > new Date(lastSyncedAt)) {
      return res.status(409).json({
        success: false,
        message: 'This item was changed on another device',
        serverItem: PantryItem.toApi(row),
      });
    }

    const { errors, data } = PantryItem.validate(req.body, { partial: true });
    if (errors.length) return badRequest(res, errors);

    const updated = await PantryItem.update(req.user.id, req.params.id, data);
    res.json({ success: true, item: PantryItem.toApi(updated) });
  } catch (err) {
    next(err);
  }
};

exports.deleteItem = async (req, res, next) => {
  try {
    const deleted = await PantryItem.remove(req.user.id, req.params.id);
    if (!deleted) return notFound(res);
    res.json({ success: true, message: 'Item deleted', id: req.params.id });
  } catch (err) {
    next(err);
  }
};
