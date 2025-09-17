// routes/courses.js
const express = require('express');
const router  = express.Router();

const auth        = require('../middleware/auth');
const requireRole = require('../middleware/role');
const upload      = require('../middleware/uploadCourse');

const courseCtrl = require('../controllers/courseController');

/* ───── READ (any logged-in user) ───── */
router.get('/',    auth, courseCtrl.getAllCourses);

/* ───── READ by class_id ───── */
router.get('/class/:classId', auth, courseCtrl.getCoursesByClassId);

/* ───── READ by subject_id ───── */
router.get('/subject/:subjectId', auth, courseCtrl.getCoursesBySubjectId);

/* ───── READ by ID (must come AFTER specific routes) ───── */
router.get('/:id', auth, courseCtrl.getCourseById);

/* ───── CREATE (teacher) ───── */
router.post(
  '/',
  auth,
  requireRole('teacher'),
  upload.array('resources', 10),
  courseCtrl.createCourse
);

/* ───── UPDATE (teacher owner OR admin) ───── */
router.put(
  '/:id',
  auth,
  requireRole('teacher', 'admin'),
  upload.array('resources', 10),
  courseCtrl.updateCourse
);

/* ───── DELETE (teacher owner OR admin) ───── */
router.delete(
  '/:id',
  auth,
  requireRole('teacher', 'admin'),
  courseCtrl.deleteCourse
);

module.exports = router;
