const jwt = require('jsonwebtoken');
const User = require('../models/User');


const generateToken = (id) =>
  jwt.sign({ id }, process.env.JWT_SECRET, { expiresIn: '7d' });

exports.register = async (req, res, next) => {
  try {
    const { name, email, password } = req.body || {};

    const errors = User.validate({ name, email, password });
    if (errors.length) {
      return res.status(400).json({ success: false, message: errors.join(', ') });
    }

    if (await User.findByEmail(email)) {
      return res
        .status(409)
        .json({ success: false, message: 'An account with this email already exists' });
    }

    const user = await User.create({ name, email, password });
    res.status(201).json({
      success: true,
      token: generateToken(user.id),
      user: User.toApi(user),
    });
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res
        .status(409)
        .json({ success: false, message: 'An account with this email already exists' });
    }
    next(err);
  }
};

exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body || {};

    if (!email || !password) {
      return res
        .status(400)
        .json({ success: false, message: 'Email and password are required' });
    }

    const user = await User.findByEmail(email);

    if (!user || !(await User.matchPassword(password, user.password))) {
      return res.status(401).json({ success: false, message: 'Invalid email or password' });
    }

    res.json({
      success: true,
      token: generateToken(user.id),
      user: User.toApi(user),
    });
  } catch (err) {
    next(err);
  }
};

exports.getMe = async (req, res) => {
  res.json({ success: true, user: User.toApi(req.user) });
};
