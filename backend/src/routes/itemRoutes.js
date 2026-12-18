const express = require('express');
const protect = require('../middleware/auth');
const {
  getItems, getSummary, getItem, createItem, updateItem, deleteItem,
} = require('../controllers/itemController');

const router = express.Router();

router.use(protect); 

router.route('/').get(getItems).post(createItem);
router.get('/summary', getSummary);
router.route('/:id').get(getItem).put(updateItem).delete(deleteItem);

module.exports = router;
