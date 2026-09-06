const jwt = require('jsonwebtoken');
const User = require('../models/User');

const protect = async (req, res, next) => {
  let token;

  if (
    req.headers.authorization &&
    req.headers.authorization.startsWith('Bearer')
  ) {
    try {
      // Get token from header
      token = req.headers.authorization.split(' ')[1];

      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'heartable_jwt_secret_key_123');
      if (decoded.type === 'refresh') {
        return res.status(401).json({ success: false, message: 'Refresh token cannot access this resource' });
      }

      // Get user from token and attach to request
      req.user = await User.findById(decoded.id).select('-password');

      if (!req.user || (decoded.version !== undefined && req.user.tokenVersion !== decoded.version)) {
        return res.status(401).json({ success: false, message: 'Not authorized, user not found' });
      }

      next();
    } catch (error) {
      console.error(error);
      return res.status(401).json({ success: false, message: 'Not authorized, token failed' });
    }
  }

  if (!token) {
    return res.status(401).json({ success: false, message: 'Not authorized, no token' });
  }
};

module.exports = { protect };
