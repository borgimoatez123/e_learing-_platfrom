const User = require('../models/User');

// @desc    Get all users
// @route   GET /api/users
// @access  Private/Admin
exports.getUsers = async (req, res) => {
  try {
    const users = await User.find().select('-password');
    res.json(users);
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Get user by ID
// @route   GET /api/users/:id
// @access  Private/Admin
exports.getUserById = async (req, res) => {
  try {
    const user = await User.findById(req.params.id).select('-password');
    
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }
    
    res.json(user);
  } catch (err) {
    console.error(err.message);
    if (err.kind === 'ObjectId') {
      return res.status(404).json({ message: 'User not found' });
    }
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Register a user
// @route   POST /api/users
// @access  Public
exports.registerUser = async (req, res) => {
  const { name, email, password, role, education_code, class_id, class_ids, subjects, profile } = req.body;

  try {
    let user = await User.findOne({ email });

    if (user) {
      return res.status(400).json({ message: 'User already exists' });
    }

    // Create user object based on role
    const userFields = {
      name,
      email,
      password, // In a real app, you would hash this password
      role,
      education_code,
      profile,
      is_approved: role === 'admin' ? true : false // Admin accounts are auto-approved
    };

    // Add role-specific fields
    if (role === 'student' && class_id) {
      userFields.class_id = class_id;
    } else if (role === 'teacher') {
      if (class_ids && class_ids.length > 0) userFields.class_ids = class_ids;
      if (subjects && subjects.length > 0) userFields.subjects = subjects;
    }

    user = new User(userFields);

    await user.save();

    res.status(201).json({ 
      message: role === 'admin' ? 'Admin registered successfully' : 'User registered successfully. Waiting for admin approval.'
    });
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Update user
// @route   PUT /api/users/:id
// @access  Private/Admin
exports.updateUser = async (req, res) => {
  const { name, email, role, education_code, class_id, class_ids, subjects, profile, is_approved } = req.body;

  try {
    let user = await User.findById(req.params.id);

    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Build user object
    const userFields = {};
    if (name) userFields.name = name;
    if (email) userFields.email = email;
    if (role) userFields.role = role;
    if (education_code) userFields.education_code = education_code;
    if (is_approved !== undefined) userFields.is_approved = is_approved;
    
    // Handle role-specific fields
    if (role === 'student' && class_id) {
      userFields.class_id = class_id;
      // Remove teacher-specific fields if role changed
      userFields.class_ids = undefined;
      userFields.subjects = undefined;
    } else if (role === 'teacher') {
      if (class_ids) userFields.class_ids = class_ids;
      if (subjects) userFields.subjects = subjects;
      // Remove student-specific fields if role changed
      userFields.class_id = undefined;
    }

    // Update profile if provided
    if (profile) {
      userFields.profile = {};
      if (profile.photo_url) userFields.profile.photo_url = profile.photo_url;
      if (profile.phone) userFields.profile.phone = profile.phone;
    }

    user = await User.findByIdAndUpdate(
      req.params.id,
      { $set: userFields },
      { new: true }
    ).select('-password');

    res.json(user);
  } catch (err) {
    console.error(err.message);
    if (err.kind === 'ObjectId') {
      return res.status(404).json({ message: 'User not found' });
    }
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Delete user
// @route   DELETE /api/users/:id
// @access  Private/Admin
exports.deleteUser = async (req, res) => {
  try {
    const user = await User.findById(req.params.id);

    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    await user.deleteOne();

    res.json({ message: 'User removed' });
  } catch (err) {
    console.error(err.message);
    if (err.kind === 'ObjectId') {
      return res.status(404).json({ message: 'User not found' });
    }
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Approve user account
// @route   PUT /api/users/approve/:id
// @access  Private/Admin
exports.approveUser = async (req, res) => {
  const { class_id } = req.body;

  try {
    let user = await User.findById(req.params.id);

    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    if (user.is_approved) {
      return res.status(400).json({ message: 'User already approved' });
    }

    // Validate class_id is provided
    if (!class_id) {
      return res.status(400).json({ message: 'class_id is required for user approval' });
    }

    // Prepare update fields
    const updateFields = { is_approved: true };

    // Handle class assignment based on user role
    if (user.role === 'student') {
      // For students, set both class_id and add to class_ids array
      updateFields.class_id = class_id;
      updateFields.$addToSet = { class_ids: class_id }; // $addToSet prevents duplicates
    } else if (user.role === 'teacher') {
      // For teachers, only add to class_ids array
      updateFields.$addToSet = { class_ids: class_id };
    }
    // For admin role, we don't assign classes

    user = await User.findByIdAndUpdate(
      req.params.id,
      updateFields,
      { new: true }
    ).select('-password');

    res.json({ message: 'User approved successfully', user });
  } catch (err) {
    console.error(err.message);
    if (err.kind === 'ObjectId') {
      return res.status(404).json({ message: 'User not found' });
    }
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Update own user account
// @route   PUT /api/users/me
// @access  Private
exports.updateOwnAccount = async (req, res) => {
  const { name, email, education_code, class_id, class_ids, subjects, profile } = req.body;

  try {
    console.log("[updateOwnAccount] called by:", req.user);
    console.log("Request body:", req.body);

    let user = await User.findById(req.user.id);

    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Build user object with limited fields that users can update
    const userFields = {};
    if (name !== undefined) userFields.name = name;
    if (email !== undefined) userFields.email = email;
    if (education_code !== undefined) userFields.education_code = education_code;

    // Handle role-specific fields based on the user's current role
    if (user.role === 'student' && class_id !== undefined) {
      userFields.class_id = class_id;
    } else if (user.role === 'teacher') {
      if (class_ids !== undefined) userFields.class_ids = class_ids;
      if (subjects !== undefined) userFields.subjects = subjects;
    }

    // Update profile if provided
    if (profile) {
      userFields.profile = user.profile || {};
      if (profile.photo_url !== undefined) userFields.profile.photo_url = profile.photo_url;
      if (profile.phone !== undefined) userFields.profile.phone = profile.phone;
    }

    user = await User.findByIdAndUpdate(
      req.user.id,
      { $set: userFields },
      { new: true, runValidators: true }
    ).select('-password');

    res.json(user);
  } catch (err) {
    console.error("[updateOwnAccount] ERROR:", err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
};


// Remove the duplicate approveUser function at the end of the file