const multer = require('multer');
const path = require('path');
const fs = require('fs');

// make sure the folder exists
fs.mkdirSync('uploads/assignments', { recursive: true });

const storage = multer.diskStorage({
  destination: (_, __, cb) => cb(null, 'uploads/assignments'),
  filename: (_, file, cb) =>
    cb(null, `${Date.now()}-${file.originalname.replace(/\s+/g, '_')}`)
});

const allowed = [
  'text/plain',
  'application/pdf',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'application/vnd.ms-powerpoint',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'image/jpeg',
  'image/png'
];

const fileFilter = (_, file, cb) =>
  allowed.includes(file.mimetype)
    ? cb(null, true)
    : cb(new Error('Unsupported file type'), false);

module.exports = multer({
  storage,
  fileFilter,
  limits: { fileSize: 10 * 1024 * 1024 } // 10 MB
});
