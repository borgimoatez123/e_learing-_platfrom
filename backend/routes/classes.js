const express = require('express');
const router = express.Router();
const auth = require('../middleware/auth');
const admin = require('../middleware/admin');
const {
  getAllClasses,
  getClassById,
  getClassNameById,
  getSubjectsByClassId,
  getSubjectById,  // Add this import
  createClass,
  updateClass,
  deleteClass
} = require('../controllers/classController');

// @route   GET /api/classes
// @desc    Get all classes
// @access  Private/Admin
router.get('/', [auth, admin], getAllClasses);

// @route   GET /api/classes/:id
// @desc    Get class by ID
// @access  Private/Admin
router.get('/:id', [auth], getClassById);

// @route   GET /api/classes/:id/name
// @desc    Get class name by ID
// @access  Public
router.get('/:id/name', getClassNameById);

// @route   GET /api/classes/:id/subjects
// @desc    Get subjects by class ID
// @access  Public
router.get('/:id/subjects', getSubjectsByClassId);

// @route   GET /api/classes/subjects/:subjectId
// @desc    Get subject by subject ID
// @access  Public
router.get('/subjects/:subjectId', getSubjectById);

// @route   POST /api/classes
// @desc    Create a new class
// @access  Private/Admin
router.post('/', [auth, admin], createClass);

// @route   PUT /api/classes/:id
// @desc    Update a class
// @access  Private/Admin
router.put('/:id', [auth, admin], updateClass);

// @route   DELETE /api/classes/:id
// @desc    Delete a class
// @access  Private/Admin
router.delete('/:id', [auth, admin], deleteClass);

module.exports = router;
