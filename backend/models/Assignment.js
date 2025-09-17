const mongoose = require('mongoose');

const submissionSchema = new mongoose.Schema(
  {
    student_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    file_url: { type: String, required: true },
    submitted_at: { type: Date, default: Date.now },
    grade: { type: Number, min: 0, max: 20 }, // adapt to your scale
    feedback: String,
    mime_type: { type: String },      // store uploaded file mime type
    original_name: { type: String },  // store original file name
  },
  { _id: false } // keep sub-docs lean
);

// Resources subdocument
const resourceSchema = new mongoose.Schema(
  {
    type: { type: String, enum: ['text', 'pdf'], required: true },
    text: { type: String },        // required when type === 'text'
    file_url: { type: String },    // required when type === 'pdf'
    added_by: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    added_at: { type: Date, default: Date.now }
  },
  { _id: true }
);

const assignmentSchema = new mongoose.Schema(
  {
    course_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Course',
      required: true,
    },
    teacher_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    class_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Class',
      required: true,
    },
    subject_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Subject',
      required: false,
    },
    title: { type: String, required: true },
    description: String,
    due_date: Date,
    resources: {
      type: [resourceSchema],
      validate: {
        validator: function(arr) {
          // ensure each resource satisfies required fields by type
          return (arr || []).every(r =>
            (r.type === 'text' && typeof r.text === 'string' && r.text.trim().length > 0) ||
            (r.type === 'pdf' && typeof r.file_url === 'string' && r.file_url.trim().length > 0)
          );
        },
        message: 'Invalid resource entry'
      }
    },
    submissions: [submissionSchema],
  },
  { timestamps: true }
);

module.exports = mongoose.models.Assignment || mongoose.model('Assignment', assignmentSchema);