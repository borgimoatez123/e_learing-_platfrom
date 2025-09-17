const express = require('express');
const router = express.Router();
const {
  getLedState,
  setLedState,
  toggleLed
} = require('../controllers/ledController');

// GET /api/led - Get current LED state (for MicroPython to check)
router.get('/', getLedState);

// POST /api/led - Set LED state (for MicroPython to notify)
router.post('/', setLedState);

// POST /api/led/toggle - Toggle LED state (for manual control)
router.post('/toggle', toggleLed);

module.exports = router;