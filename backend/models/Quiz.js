const mongoose = require('mongoose');

const questionSchema = new mongoose.Schema(
  {
    question:       { type: String, required: true },
    choices:        { type: [String], required: true },   // min 2, max whatever
    correct_answer: { type: String, required: true },
    time_limit:     { type: Number, default: 60 }        // time limit in seconds for this question
  },
  { _id: false }
);

const resultSchema = new mongoose.Schema(
  {
    student_id:   { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    answers:      { type: [String], required: true },
    score:        { type: Number, min: 0 },
    submitted_at: { type: Date, default: Date.now },
    time_taken:   { type: Number, default: 0 }           // total time taken in seconds
  },
  { _id: false }
);

const quizSchema = new mongoose.Schema(
  {
    title:            { type: String, required: true },
    questions:        { type: [questionSchema], required: true },
    target_class_id:  { type: mongoose.Schema.Types.ObjectId, ref: 'Class', required: true },
    teacher_id:       { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    course_id:        { type: mongoose.Schema.Types.ObjectId, ref: 'Course', required: true },
    due_date:         Date,
    quiz_time_limit:  { type: Number, default: 0 },      // overall quiz time limit in seconds (0 = no limit)
    auto_submit:      { type: Boolean, default: true },   // auto-submit when time expires
    results:          [resultSchema]
  },
  { timestamps: true }
);

module.exports =
  mongoose.models.Quiz || mongoose.model('Quiz', quizSchema);
