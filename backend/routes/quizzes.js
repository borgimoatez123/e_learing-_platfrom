// routes/quizzes.js
const express   = require('express');
const router    = express.Router();

const auth        = require('../middleware/auth');
const requireRole = require('../middleware/role');

const {
  createQuiz,
  listMyQuizzes,
  updateQuiz,
  getQuizForStudent,
  submitQuiz,
  getQuizzesByClass  // ← Add the new function
} = require('../controllers/quizController');

/* ─────────────── Teacher / Admin endpoints ─────────────── */

// 1) create a new quiz
router.post(
  '/',
  auth,
  requireRole('teacher'),
  createQuiz
);

// 2) list a teacher's own quizzes (or all quizzes if admin)
router.get(
  '/',
  auth,
  requireRole('teacher', 'admin'),
  listMyQuizzes
);

// 3) edit an existing quiz
router.put(
  '/:id',
  auth,
  requireRole('teacher', 'admin'),
  updateQuiz
);

/* ─────────────── Student endpoints ─────────────── */

// 4) NEW: get quizzes by class ID (for students)
router.get(
  '/class/:classId',
  auth,
  requireRole('student'),
  getQuizzesByClass
);

// 5) fetch quiz (questions only, no answers)
router.get(
  '/:id',
  auth,
  requireRole('student'),
  getQuizForStudent
);

// 6) submit or re-submit answers
router.post(
  '/:id/submit',
  auth,
  requireRole('student'),
  submitQuiz
);

module.exports = router;
