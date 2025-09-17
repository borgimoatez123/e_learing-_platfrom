const mongoose = require('mongoose');

const ProfileSchema = new mongoose.Schema({
  photo_url: {
    type: String,
    default: ''
  },
  phone: {
    type: String,
    default: ''
  }
});

const UserSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true
  },
  email: {
    type: String,
    required: true,
    unique: true
  },
  password: {
    type: String,
    required: true
  },
  role: {
    type: String,
    enum: ['student', 'teacher', 'admin'],
    default: 'student'
  },
  education_code: {
    type: String,
    default: ''
  },
  // Only for student
  class_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Class'
  },
  // For both students and teachers - array of class IDs
  class_ids: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Class'
  }],
  // Only for teacher
  subjects: [{
    type: String
  }],
  profile: ProfileSchema,
  is_approved: {
    type: Boolean,
    default: false
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

module.exports = mongoose.model('User', UserSchema);