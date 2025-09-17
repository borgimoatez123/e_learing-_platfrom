const SensorData = require('../models/SensorData');

// Save sensor data from IoT device
exports.saveSensorData = async (req, res) => {
  try {
    const { temperature, humidity, relay } = req.body;

    // Validate required fields
    if (temperature === undefined || humidity === undefined || !relay) {
      return res.status(400).json({ 
        message: 'Missing required fields: temperature, humidity, relay' 
      });
    }

    // Validate data ranges
    if (temperature < -50 || temperature > 100) {
      return res.status(400).json({ 
        message: 'Temperature must be between -50°C and 100°C' 
      });
    }

    if (humidity < 0 || humidity > 100) {
      return res.status(400).json({ 
        message: 'Humidity must be between 0% and 100%' 
      });
    }

    if (!['ON', 'OFF'].includes(relay)) {
      return res.status(400).json({ 
        message: 'Relay state must be ON or OFF' 
      });
    }

    // Create and save sensor data
    const sensorData = new SensorData({
      temperature: parseFloat(temperature),
      humidity: parseFloat(humidity),
      relay: relay.toUpperCase()
    });

    await sensorData.save();

    console.log(`Sensor data saved: ${temperature}°C, ${humidity}%, Relay: ${relay}`);
    
    res.status(201).json({ 
      message: 'Data saved successfully',
      data: sensorData
    });

  } catch (err) {
    console.error('Error saving sensor data:', err);
    res.status(500).json({ 
      message: 'Server error while saving data',
      error: err.message 
    });
  }
};

// Get recent sensor data (optional endpoint for monitoring)
exports.getRecentData = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit) || 50;
    const data = await SensorData.find()
      .sort({ createdAt: -1 })  // Sort by latest createdAt first
      .limit(limit);
    
    res.json(data);
  } catch (err) {
    console.error('Error fetching sensor data:', err);
    res.status(500).json({ 
      message: 'Server error while fetching data',
      error: err.message 
    });
  }
};

// Get data by date range (optional)
exports.getDataByDateRange = async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    
    if (!startDate || !endDate) {
      return res.status(400).json({ 
        message: 'startDate and endDate query parameters are required' 
      });
    }

    const data = await SensorData.find({
      createdAt: {
        $gte: new Date(startDate),
        $lte: new Date(endDate)
      }
    }).sort({ createdAt: -1 });

    res.json(data);
  } catch (err) {
    console.error('Error fetching data by date range:', err);
    res.status(500).json({ 
      message: 'Server error while fetching data',
      error: err.message 
    });
  }
};