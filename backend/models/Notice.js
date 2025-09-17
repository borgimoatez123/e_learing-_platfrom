const mongoose = require('mongoose');

const noticeSchema = new mongoose.Schema(
  {
    title:       { type: String, required: true },
    date:        { type: Date,   required: true, default: Date.now },
    description: { type: String, required: true },
    type:        {
      type: String,
      enum: ['vacation', 'exam', 'info', 'event'],
      required: true
    },
    class_ids:   [{ type: mongoose.Schema.Types.ObjectId, ref: 'Class' }] // Array of class IDs
  },
  { timestamps: true }
);

module.exports =
  mongoose.models.Notice || mongoose.model('Notice', noticeSchema);
