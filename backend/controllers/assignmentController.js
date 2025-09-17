const Assignment = require('../models/Assignment'); 
const path = require('path');
const mongoose = require('mongoose');
const fs = require('fs');

// ---------------- Teachers ----------------
exports.createAssignment = async (req, res) => {
  try {
    // optional: validate subject_id if provided
    const { subject_id, ...rest } = req.body;
    if (subject_id && !mongoose.Types.ObjectId.isValid(subject_id)) {
      return res.status(400).json({ message: 'Invalid subject_id' });
    }

    const assignment = await Assignment.create({
      ...rest,
      ...(subject_id ? { subject_id } : {}),
      teacher_id: req.user.id // secure; ignore any teacher_id from body
    });
    res.status(201).json(assignment);
  } catch (err) {
    console.error(err);
    res.status(400).json({ message: err.message });
  }
};

// optional: teachers list their own assignments
exports.listMyAssignments = async (req, res) => {
  const query = req.user.role === 'teacher'
    ? { teacher_id: req.user.id }
    : {}; // admins see all
  const list = await Assignment.find(query).sort('-createdAt');
  res.json(list);
};

// Add: list by subject (keeps teacher/admin visibility rules)
exports.listBySubject = async (req, res) => {
  try {
    const { subjectId } = req.params;
    if (!mongoose.Types.ObjectId.isValid(subjectId)) {
      return res.status(400).json({ message: 'Invalid subject id' });
    }

    const roleFilter = req.user.role === 'teacher'
      ? { teacher_id: req.user.id }
      : {}; // admins see all

    const list = await Assignment.find({
      ...roleFilter,
      subject_id: subjectId
    }).sort('-createdAt');

    res.json(list);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};

// Public: list assignments by class id (no auth required)
exports.listByClassPublic = async (req, res) => {
  try {
    const { classId } = req.params;
    if (!mongoose.Types.ObjectId.isValid(classId)) {
      return res.status(400).json({ message: 'Invalid class id' });
    }

    const list = await Assignment.find({ class_id: classId }).sort('-createdAt');
    return res.json(list);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
};

// Teacher: add a TEXT resource to assignment
exports.addResourceText = async (req, res) => {
  try {
    const { id } = req.params;
    const { content } = req.body;

    if (!content || !content.trim()) {
      return res.status(400).json({ message: 'Text content is required' });
    }

    const assignment = await Assignment.findById(id);
    if (!assignment) return res.status(404).json({ message: 'Assignment not found' });

    // ensure the caller is the owner teacher
    if (!assignment.teacher_id.equals(req.user.id)) {
      return res.status(403).json({ message: 'Forbidden: only the owning teacher can add resources' });
    }

    assignment.resources = assignment.resources || [];
    assignment.resources.push({
      type: 'text',
      text: content.trim(),
      added_by: req.user.id,
      added_at: new Date()
    });

    await assignment.save();
    const resource = assignment.resources[assignment.resources.length - 1];
    res.status(201).json({ message: 'Resource added', resource });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};

// Teacher: add a PDF resource to assignment
exports.addResourcePdf = async (req, res) => {
  try {
    const { id } = req.params;

    if (!req.file) {
      return res.status(400).json({ message: 'No file uploaded' });
    }

    const assignment = await Assignment.findById(id);
    if (!assignment) return res.status(404).json({ message: 'Assignment not found' });

    // ensure the caller is the owner teacher
    if (!assignment.teacher_id.equals(req.user.id)) {
      return res.status(403).json({ message: 'Forbidden: only the owning teacher can add resources' });
    }

    const fileUrl = path.join('/uploads/assignments', req.file.filename);

    assignment.resources = assignment.resources || [];
    assignment.resources.push({
      type: 'pdf',
      file_url: fileUrl,
      added_by: req.user.id,
      added_at: new Date()
    });

    await assignment.save();
    const resource = assignment.resources[assignment.resources.length - 1];
    res.status(201).json({ message: 'Resource added', resource });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};

// ---------------- Students ----------------
exports.submitAssignment = async (req, res) => {
  try {
    // Support either single('file') or fields([{file},{image}])
    const uploaded =
      req.file ||
      (req.files && Array.isArray(req.files.file) && req.files.file[0]) ||
      (req.files && Array.isArray(req.files.image) && req.files.image[0]);

    if (!uploaded) {
      return res.status(400).json({ message: 'No file uploaded. Use a form-data key named "file" or "image".' });
    }

    // Enforce images only
    const isImage = uploaded.mimetype && uploaded.mimetype.startsWith('image/');
    if (!isImage) {
      return res.status(400).json({ message: 'Only image files are allowed for student submissions' });
    }

    const assignment = await Assignment.findById(req.params.id);
    if (!assignment)
      return res.status(404).json({ message: 'Assignment not found' });

    // prevent double submission – overwrite if student already submitted
    const idx = assignment.submissions.findIndex(sub =>
      sub.student_id.equals(req.user.id)
    );

    const fileUrl = path.join('/uploads/assignments', uploaded.filename);

    const submission = {
      student_id: req.user.id,
      file_url: fileUrl,
      submitted_at: new Date(),
      mime_type: uploaded.mimetype,
      original_name: uploaded.originalname
    };

    if (idx >= 0) assignment.submissions[idx] = submission;
    else assignment.submissions.push(submission);

    await assignment.save();
    res.status(200).json({ message: 'Submitted', submission });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};
