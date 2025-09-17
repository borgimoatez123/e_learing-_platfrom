const Class = require('../models/Class');
const User = require('../models/User');

// @desc    Get all classes
// @route   GET /api/classes
// @access  Private/Admin
exports.getAllClasses = async (req, res) => {
  try {
    const classes = await Class.find().populate('students', 'name email').populate('teachers', 'name email').populate('subjects.teacher_id', 'name email');
    res.json(classes);
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Get class by ID
// @route   GET /api/classes/:id
// @access  Private/Admin
exports.getClassById = async (req, res) => {
  try {
    const classData = await Class.findById(req.params.id).populate('students', 'name email').populate('teachers', 'name email').populate('subjects.teacher_id', 'name email');
    if (!classData) return res.status(404).json({ message: 'Class not found' });
    res.json(classData);
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Create new class
// @route   POST /api/classes
// @access  Private/Admin
exports.createClass = async (req, res) => {
  const { name, students, teachers, subjects } = req.body;
  try {
    const classExists = await Class.findOne({ name });
    if (classExists) return res.status(400).json({ message: 'Class already exists' });

    const newClass = new Class({ name, students, teachers, subjects });
    await newClass.save();

    res.status(201).json(newClass);
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Update class
// @route   PUT /api/classes/:id
// @access  Private/Admin
exports.updateClass = async (req, res) => {
  const { name, students, teachers, subjects } = req.body;
  try {
    let classData = await Class.findById(req.params.id);
    if (!classData) return res.status(404).json({ message: 'Class not found' });

    classData.name = name || classData.name;
    if (students) classData.students = students;
    if (teachers) classData.teachers = teachers;
    if (subjects) classData.subjects = subjects;

    await classData.save();

    res.json(classData);
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Delete class
// @route   DELETE /api/classes/:id
// @access  Private/Admin
exports.deleteClass = async (req, res) => {
  try {
    const classData = await Class.findById(req.params.id);
    if (!classData) return res.status(404).json({ message: 'Class not found' });

    await classData.deleteOne();
    res.json({ message: 'Class deleted successfully' });
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Get class name by ID
// @route   GET /api/classes/:id/name
// @access  Public
exports.getClassNameById = async (req, res) => {
  try {
    const classData = await Class.findById(req.params.id).select('name');
    if (!classData) return res.status(404).json({ message: 'Class not found' });
    res.json({ name: classData.name });
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// @desc    Get subjects by class ID
// @route   GET /api/classes/:id/subjects
// @access  Public
exports.getSubjectsByClassId = async (req, res) => {
  try {
    const classData = await Class.findById(req.params.id)
      .select('subjects')
      .populate('subjects.teacher_id', 'name email');
    
    if (!classData) return res.status(404).json({ message: 'Class not found' });
    
    // The getSubjectsByClassId function already includes subject_id in response
    const subjectsWithId = classData.subjects.map(subject => ({
      subject_id: subject.subject_id,  // Auto-generated ID is included
      name: subject.name,
      teacher_id: subject.teacher_id
    }));
    
    res.json({ subjects: subjectsWithId });
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};

// Add new endpoint to get subject by subject_id
// @desc    Get subject by subject ID
// @route   GET /api/classes/subjects/:subjectId
// @access  Public
exports.getSubjectById = async (req, res) => {
  try {
    const classData = await Class.findOne(
      { 'subjects.subject_id': req.params.subjectId },
      { 'subjects.$': 1 }
    ).populate('subjects.teacher_id', 'name email');
    
    if (!classData || !classData.subjects.length) {
      return res.status(404).json({ message: 'Subject not found' });
    }
    
    const subject = classData.subjects[0];
    res.json({
      subject_id: subject.subject_id,
      name: subject.name,
      teacher_id: subject.teacher_id
    });
  } catch (err) {
    console.error(err.message);
    res.status(500).json({ message: 'Server Error' });
  }
};
