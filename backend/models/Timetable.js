const mongoose = require('mongoose');

const slotSchema = new mongoose.Schema(
  {
    start_time: { type: String, required: true }, // e.g. "08:00"
    end_time:   { type: String, required: true }, // e.g. "09:30"
    subject:    { type: String, required: true },
    room:       { type: String, required: true },
    teacher_id: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true }
  },
  { _id: false }
);

const timetableSchema = new mongoose.Schema(
  {
    class_id: { type: mongoose.Schema.Types.ObjectId, ref: 'Class', required: true },
    day:      { type: String, required: true, enum: ['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'] },
    slots:    { type: [slotSchema], required: true }
  },
  { timestamps: true }
);

module.exports =
  mongoose.models.Timetable || mongoose.model('Timetable', timetableSchema);
