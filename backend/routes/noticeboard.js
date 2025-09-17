// routes/noticeboard.js
const router = require('express').Router();
const auth        = require('../middleware/auth');
const requireRole = require('../middleware/role');

const {
  listNotices,
  getNoticesByClassId,
  createNotice,
  updateNotice,
  deleteNotice
} = require('../controllers/noticeController');

/* ─────────── Anyone logged-in may read ─────────── */
router.get('/', auth, listNotices);

/* ─────────── Get notices by class ID ─────────── */
router.get('/class/:classId',  getNoticesByClassId);

/* ─────────── Teacher OR Admin write access ─────────── */
router.post(
  '/',
  auth,
  requireRole('teacher', 'admin'),   // ⬅ create
  createNotice
);

router.put(
  '/:id',
  auth,
  requireRole('teacher', 'admin'),   // ⬅ update
  updateNotice
);

router.delete(
  '/:id',
  auth,
  requireRole('teacher', 'admin'),   // ⬅ delete
  deleteNotice
);

module.exports = router;
