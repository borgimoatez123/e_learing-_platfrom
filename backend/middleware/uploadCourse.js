const multer = require('multer');
const fs     = require('fs');
const path   = require('path');

fs.mkdirSync('uploads/courses', { recursive: true });

const storage = multer.diskStorage({
  destination: (_, __, cb) => cb(null, 'uploads/courses'),
  filename: (_req, file, cb) =>
    cb(null, `${Date.now()}-${file.originalname.replace(/\s+/g, '_')}`)
});

const allowed = [
  'application/pdf',
  'image/jpeg',
  'image/png'
];

const fileFilter = (_req, file, cb) =>
  allowed.includes(file.mimetype)
    ? cb(null, true)
    : cb(new Error('Only PDF / JPG / PNG allowed'), false);

module.exports = multer({
  storage,
  fileFilter,
  limits: { fileSize: 15 * 1024 * 1024 } // 15 MB max
});
