const User = require('../models/User');

// Middleware to check if user is an admin
module.exports = async function(req, res, next) {
  try {
    // Get user from database
    const user = await User.findById(req.user.id);

    // Check if user exists and is an admin
    if (!user || user.role !== 'admin') {
      return res.status(403).json({ message: 'Access denied. Admin privileges required.' });
    }

    next();
  } catch (err) {
    console.error('Error in admin middleware:', err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};