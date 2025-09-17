const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const requireRole = require('../middleware/role');
const upload = require('../middleware/upload');
const {
  createAssignment,
  listMyAssignments,
  submitAssignment
} = require('../controllers/assignmentController');
const {
  listBySubject
} = require('../controllers/assignmentController');
const {
  addResourceText,
  addResourcePdf
} = require('../controllers/assignmentController');
const {
  listByClassPublic
} = require('../controllers/assignmentController');

// ---------- teachers ----------
router.post(
  '/',
  auth,
  requireRole('teacher'),
  createAssignment
);
router.get(
  '/',
  auth,
  requireRole('teacher', 'admin'),
  listMyAssignments
);
// Optional: list assignments by subject for teachers/admins
router.get(
  '/subject/:subjectId',
  auth,
  requireRole('teacher', 'admin'),
  listBySubject
);

// ---------- public ----------
// Anyone can get assignments by class id
router.get(
  '/class/:classId',
  listByClassPublic
);

// Teacher adds TEXT resource
router.post(
  '/:id/resources/text',
  auth,
  requireRole('teacher'),
  addResourceText
);

// Teacher adds PDF resource (upload)
router.post(
  '/:id/resources/pdf',
  auth,
  requireRole('teacher'),
  upload.single('file'),
  addResourcePdf
);

// ---------- students ----------
// Accept both "file" and "image" as valid form-data keys, and convert Multer errors to JSON
router.post(
  '/:id/submit',
  auth,
  requireRole('student'),
  (req, res, next) => {
    const handler = upload.fields([
      { name: 'file', maxCount: 1 },
      { name: 'image', maxCount: 1 }
    ]);
    handler(req, res, function (err) {
      if (err) {
        if (err.name === 'MulterError' && err.code === 'LIMIT_UNEXPECTED_FILE') {
          return res.status(400).json({ message: 'Unexpected file field. Use a single form-data key named "file" or "image".' });
        }
        return res.status(400).json({ message: err.message });
      }
      next();
    });
  },
  submitAssignment
);

module.exports = router;
