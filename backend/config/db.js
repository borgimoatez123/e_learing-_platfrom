const mongoose = require('mongoose');

// MongoDB Connection URI from environment variables
const MONGODB_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/smartSchoolDB';

// Connect to MongoDB
const connectDB = async () => {
  try {
    await mongoose.connect(MONGODB_URI);
    console.log('Connected to MongoDB successfully');
  } catch (err) {
    console.error('Failed to connect to MongoDB', err);
    // Exit process with failure
    process.exit(1);
  }
};

module.exports = connectDB;