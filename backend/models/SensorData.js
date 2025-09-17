const mongoose = require('mongoose');

const sensorDataSchema = new mongoose.Schema(
  {
    temperature: {
      type: Number,
      required: true,
      min: -50,
      max: 100
    },
    humidity: {
      type: Number,
      required: true,
      min: 0,
      max: 100
    },
    relay: {
      type: String,
      enum: ['ON', 'OFF'],
      required: true
    },
    device_id: {
      type: String,
      default: 'ESP32_DHT22'
    },
    location: {
      type: String,
      default: 'Room'
    }
  },
  { 
    timestamps: true // Automatically adds createdAt and updatedAt
  }
);

// Add index for efficient querying by date
sensorDataSchema.index({ createdAt: -1 });

module.exports = mongoose.model('SensorData', sensorDataSchema);