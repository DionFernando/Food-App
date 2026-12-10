const mongoose = require('mongoose');

const CATEGORIES = [
  'Dairy', 'Meat & Fish', 'Vegetables', 'Fruits', 'Grains & Bakery',
  'Spices', 'Beverages', 'Snacks', 'Other',
];
const UNITS = ['pcs', 'g', 'kg', 'ml', 'l', 'pack'];
const LOCATIONS = ['Fridge', 'Freezer', 'Pantry'];

const pantryItemSchema = new mongoose.Schema(
  {
    clientId: { type: String, required: true },
    user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    name: {
      type: String,
      required: [true, 'Item name is required'],
      trim: true,
      maxlength: [60, 'Name must be 60 characters or fewer'],
    },
    category: {
      type: String,
      enum: { values: CATEGORIES, message: 'Invalid category' },
      default: 'Other',
    },
    quantity: {
      type: Number,
      required: [true, 'Quantity is required'],
      min: [0, 'Quantity cannot be negative'],
    },
    unit: { type: String, enum: { values: UNITS, message: 'Invalid unit' }, default: 'pcs' },
    location: {
      type: String,
      enum: { values: LOCATIONS, message: 'Invalid storage location' },
      default: 'Pantry',
    },
    expiryDate: { type: Date, required: [true, 'Expiry date is required'] },
    notes: { type: String, trim: true, maxlength: [200, 'Notes must be 200 characters or fewer'] },
  },
  { timestamps: true }
);

pantryItemSchema.index({ user: 1, clientId: 1 }, { unique: true });

pantryItemSchema.methods.toApi = function () {
  return {
    id: this.clientId,
    name: this.name,
    category: this.category,
    quantity: this.quantity,
    unit: this.unit,
    location: this.location,
    expiryDate: this.expiryDate,
    notes: this.notes || '',
    createdAt: this.createdAt,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model('PantryItem', pantryItemSchema);
module.exports.CATEGORIES = CATEGORIES;
module.exports.UNITS = UNITS;
module.exports.LOCATIONS = LOCATIONS;
