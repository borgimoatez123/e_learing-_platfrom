// models/Course.js
const mongoose = require('mongoose');

const resourceSchema = new mongoose.Schema(
  {
    type: {
      type: String,
      enum: ['pdf', 'image', 'video', 'text'],
      required: true
    },
    url: { type: String, required: true }
  },
  { _id: false }
);

const courseSchema = new mongoose.Schema(
  {
    title:       { type: String, required: true },
    description: { type: String },
    teacher_id:  { type: mongoose.Schema.Types.ObjectId, ref: 'User',  required: true },
    class_id:    { type: mongoose.Schema.Types.ObjectId, ref: 'Class', required: true },
    subject_id:  { type: mongoose.Schema.Types.ObjectId, required: true },
    subject:     { type: String, required: true },
    resources:   [resourceSchema],
    is_online:   { type: Boolean, default: false }
  },
  { timestamps: true }
);

module.exports =
  mongoose.models.Course || mongoose.model('Course', courseSchema);
