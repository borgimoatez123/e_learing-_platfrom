const express = require('express');
const router = express.Router();
const {
  saveSensorData,
  getRecentData,
  getDataByDateRange
} = require('../controllers/sensorController');

// POST /api/sensors/data - Save sensor data from IoT device (public endpoint)
router.post('/data', saveSensorData);

// GET /api/sensors/recent - Get recent sensor data (optional monitoring endpoint)
router.get('/recent', getRecentData);

// GET /api/sensors/range - Get data by date range (optional)
router.get('/range', getDataByDateRange);

module.exports = router;