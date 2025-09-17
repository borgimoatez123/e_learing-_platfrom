const express = require('express');
const router = express.Router();
const { 
  getUsers, 
  getUserById, 
  registerUser, 
  updateUser, 
  deleteUser, 
  approveUser,
  updateOwnAccount 
} = require('../controllers/userController');
const auth = require('../middleware/auth');
const admin = require('../middleware/admin');

// @route   GET api/users
// @desc    Get all users
// @access  Private/Admin
router.get('/', [auth, admin], getUsers);

// @route   GET api/users/:id
// @desc    Get user by ID
// @access  Private/Admin
router.get('/:id', [auth, admin], getUserById);

// @route   POST api/users
// @desc    Register a user
// @access  Public
router.post('/', registerUser);

// @route   PUT api/users/me
// @desc    Update own user account
// @access  Private
router.put('/me', auth, updateOwnAccount);


// @route   PUT api/users/approve/:id
// @desc    Approve user account
// @access  Private/Admin
router.put('/approve/:id', [auth, admin], approveUser);



// @route   PUT api/users/:id
// @desc    Update user
// @access  Private/Admin
router.put('/:id', [auth, admin], updateUser);

// @route   DELETE api/users/:id
// @desc    Delete user
// @access  Private/Admin
router.delete('/:id', [auth, admin], deleteUser);

module.exports = router;