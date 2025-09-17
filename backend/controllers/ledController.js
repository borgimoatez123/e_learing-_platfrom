let ledState = "off"; // Global LED state

// GET /api/led - Get current LED state
exports.getLedState = async (req, res) => {
  try {
    res.json({ led: ledState });
  } catch (err) {
    console.error('Error getting LED state:', err);
    res.status(500).json({ 
      message: 'Server error while getting LED state',
      error: err.message 
    });
  }
};

// POST /api/led - Set LED state and notify
exports.setLedState = async (req, res) => {
  try {
    const { led } = req.body;
    
    if (!led || !['on', 'off'].includes(led.toLowerCase())) {
      return res.status(400).json({ 
        message: 'Invalid LED state. Must be "on" or "off"' 
      });
    }
    
    ledState = led.toLowerCase();
    console.log(`LED state changed to: ${ledState}`);
    
    res.json({ 
      message: 'LED state updated successfully',
      led: ledState 
    });
  } catch (err) {
    console.error('Error setting LED state:', err);
    res.status(500).json({ 
      message: 'Server error while setting LED state',
      error: err.message 
    });
  }
};

// POST /api/led/toggle - Toggle LED state
exports.toggleLed = async (req, res) => {
  try {
    ledState = ledState === "on" ? "off" : "on";
    console.log(`LED toggled to: ${ledState}`);
    
    res.json({ 
      message: 'LED state toggled successfully',
      led: ledState 
    });
  } catch (err) {
    console.error('Error toggling LED state:', err);
    res.status(500).json({ 
      message: 'Server error while toggling LED state',
      error: err.message 
    });
  }
};