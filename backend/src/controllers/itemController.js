const PantryItem = require('../models/PantryItem');

const EDITABLE_FIELDS = ['name', 'category', 'quantity', 'unit', 'location', 'expiryDate', 'notes'];
const DAY_MS = 24 * 60 * 60 * 1000;
const EXPIRING_SOON_DAYS = 3;

const pickFields = (body) => {
  const data = {};
  EDITABLE_FIELDS.forEach((f) => {
    if (body[f] !== undefined) data[f] = body[f];
  });
  return data;
};

const handleError = (err, res, next) => {
  if (err.name === 'ValidationError') {
    const message = Object.values(err.errors).map((e) => e.message).join(', ');
    return res.status(400).json({ success: false, message });
  }
  if (err.name === 'CastError') {
    return res.status(400).json({ success: false, message: `Invalid value for ${err.path}` });
  }
  next(err);
};

const escapeRegex = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

exports.getItems = async (req, res, next) => {
  try {
    const filter = { user: req.user._id };
    const { search, category, location } = req.query;

    if (search) filter.name = { $regex: escapeRegex(search), $options: 'i' };
    if (category) filter.category = category;
    if (location) filter.location = location;

    const items = await PantryItem.find(filter).sort({ expiryDate: 1 }); 
    res.json({ success: true, count: items.length, items: items.map((i) => i.toApi()) });
  } catch (err) {
    handleError(err, res, next);
  }
};

exports.getSummary = async (req, res, next) => {
  try {
    const items = await PantryItem.find({ user: req.user._id });
    const now = Date.now();
    const soonLimit = now + EXPIRING_SOON_DAYS * DAY_MS;

    const summary = { total: items.length, expired: 0, expiringSoon: 0, fresh: 0, byCategory: {} };
    items.forEach((i) => {
      const t = new Date(i.expiryDate).getTime();
      if (t < now) summary.expired++;
      else if (t <= soonLimit) summary.expiringSoon++;
      else summary.fresh++;
      summary.byCategory[i.category] = (summary.byCategory[i.category] || 0) + 1;
    });

    res.json({ success: true, summary });
  } catch (err) {
    handleError(err, res, next);
  }
};

exports.getItem = async (req, res, next) => {
  try {
    const item = await PantryItem.findOne({ user: req.user._id, clientId: req.params.id });
    if (!item) return res.status(404).json({ success: false, message: 'Item not found' });
    res.json({ success: true, item: item.toApi() });
  } catch (err) {
    handleError(err, res, next);
  }
};

exports.createItem = async (req, res, next) => {
  try {
    const clientId = req.body.id;
    if (!clientId) {
      return res.status(400).json({ success: false, message: 'Item id (UUID) is required' });
    }

    const existing = await PantryItem.findOne({ user: req.user._id, clientId });
    if (existing) return res.status(200).json({ success: true, item: existing.toApi() });

    const item = await PantryItem.create({ ...pickFields(req.body), clientId, user: req.user._id });
    res.status(201).json({ success: true, item: item.toApi() });
  } catch (err) {
    handleError(err, res, next);
  }
};

exports.updateItem = async (req, res, next) => {
  try {
    const item = await PantryItem.findOne({ user: req.user._id, clientId: req.params.id });
    if (!item) return res.status(404).json({ success: false, message: 'Item not found' });

    const { lastSyncedAt } = req.body;
    if (lastSyncedAt && new Date(item.updatedAt) > new Date(lastSyncedAt)) {
      return res.status(409).json({
        success: false,
        message: 'This item was changed on another device',
        serverItem: item.toApi(),
      });
    }

    Object.assign(item, pickFields(req.body));
    await item.save(); 
    res.json({ success: true, item: item.toApi() });
  } catch (err) {
    handleError(err, res, next);
  }
};

exports.deleteItem = async (req, res, next) => {
  try {
    const item = await PantryItem.findOneAndDelete({ user: req.user._id, clientId: req.params.id });
    if (!item) return res.status(404).json({ success: false, message: 'Item not found' });
    res.json({ success: true, message: 'Item deleted', id: req.params.id });
  } catch (err) {
    handleError(err, res, next);
  }
};
