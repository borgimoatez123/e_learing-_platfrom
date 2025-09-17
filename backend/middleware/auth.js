const jwt = require('jsonwebtoken');

module.exports = function(req, res, next) {
  // Get token from header - try both x-auth-token and Authorization header
  let token = req.header('x-auth-token');
  
  // If no x-auth-token, check Authorization header
  if (!token && req.header('Authorization')) {
    // Format: "Bearer token"
    const bearerHeader = req.header('Authorization');
    if (bearerHeader.startsWith('Bearer ')) {
      token = bearerHeader.substring(7);
    }
  }

  // Check if no token
  if (!token) {
    return res.status(401).json({ message: 'No token, authorization denied' });
  }

  try {
    // Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'smartschooljwtsecret');

    // Add user from payload
    req.user = decoded.user;
    next();
  } catch (err) {
    res.status(401).json({ message: 'Token is not valid' });
  }
};