const router = require('express').Router();
const auth        = require('../middleware/auth');
const requireRole = require('../middleware/role');

const {
  listTimetables,
  createTimetable,
  updateTimetable,
  deleteTimetable
} = require('../controllers/timetableController');

/* ───────── anyone logged-in can READ ───────── */
router.get('/', listTimetables);

/* ───────── ADMIN-only write access ───────── */
router.post('/',    auth, requireRole('admin'), createTimetable);
router.put('/:id',  auth, requireRole('admin'), updateTimetable);
router.delete('/:id', auth, requireRole('admin'), deleteTimetable);

module.exports = router;
