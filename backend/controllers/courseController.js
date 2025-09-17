// controllers/courseController.js
const Course = require('../models/Course');
const mongoose = require('mongoose');

const YT_REGEX = /^(https?:\/\/)?(www\.)?(youtube\.com\/watch\?v=|youtu\.be\/)/i;

/* ──────────────  READ (all roles)  ────────────── */
async function getAllCourses(_req, res) {
  try {
    const courses = await Course.find()
      .populate('teacher_id', 'name email')
      .populate('class_id',   'name');
    res.json(courses);
  } catch (err) {
    console.error('Error in getAllCourses:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
}

async function getCourseById(req, res) {
  try {
    const { id } = req.params;
    
    // Validate ObjectId format
    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({ message: 'Invalid course ID format' });
    }
    
    const course = await Course.findById(id)
      .populate('teacher_id', 'name email')
      .populate('class_id',   'name');
    if (!course) return res.status(404).json({ message: 'Course not found' });
    res.json(course);
  } catch (err) {
    console.error('Error in getCourseById:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
}

/* ──────────────  CREATE (teacher)  ────────────── */
async function createCourse(req, res) {
  try {
    const resources = collectResources(req);
    const course = await Course.create({
      title:       req.body.title,
      description: req.body.description,
      class_id:    req.body.class_id,
      subject_id:  req.body.subject_id,
      subject:     req.body.subject,
      is_online:   req.body.is_online,
      teacher_id:  req.user.id,
      resources
    });
    res.status(201).json(course);
  } catch (err) {
    console.error(err);
    res.status(400).json({ message: err.message });
  }
}

/* ──────────────  UPDATE (teacher owner | admin)  ────────────── */
async function updateCourse(req, res) {
  try {
    const course = await Course.findById(req.params.id);
    if (!course) return res.status(404).json({ message: 'Course not found' });

    const owns = course.teacher_id.equals(req.user.id);
    if (!owns && req.user.role !== 'admin')
      return res.status(403).json({ message: 'Forbidden' });

    /* basic editable fields - include subject_id */
    ['title','description','subject','subject_id','class_id','is_online'].forEach(f => {
      if (req.body[f] !== undefined) course[f] = req.body[f];
    });

    /* append newly-uploaded resources (if any) */
    const newRes = collectResources(req);
    if (newRes.length) course.resources.push(...newRes);

    await course.save();
    res.json(course);
  } catch (err) {
    console.error(err);
    res.status(400).json({ message: err.message });
  }
}

// Add new function to get courses by subject_id
async function getCoursesBySubjectId(req, res) {
  try {
    const { subjectId } = req.params;
    
    // Validate ObjectId format
    if (!mongoose.Types.ObjectId.isValid(subjectId)) {
      return res.status(400).json({ message: 'Invalid subject ID format' });
    }
    
    const courses = await Course.find({ subject_id: subjectId })
      .populate('teacher_id', 'name email')
      .populate('class_id', 'name');
    
    res.json(courses);
  } catch (err) {
    console.error('Error in getCoursesBySubjectId:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
}

// Add new function to get courses by class_id
async function getCoursesByClassId(req, res) {
  try {
    const { classId } = req.params;
    
    // Validate ObjectId format
    if (!mongoose.Types.ObjectId.isValid(classId)) {
      return res.status(400).json({ message: 'Invalid class ID format' });
    }
    
    const courses = await Course.find({ class_id: classId })
      .populate('teacher_id', 'name email')
      .populate('class_id', 'name');
    
    res.json(courses);
  } catch (err) {
    console.error('Error in getCoursesByClassId:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
}

/* ──────────────  DELETE (teacher owner | admin)  ────────────── */
async function deleteCourse(req, res) {
  try {
    const course = await Course.findById(req.params.id);
    if (!course) return res.status(404).json({ message: 'Course not found' });

    const owns = course.teacher_id.equals(req.user.id);
    if (!owns && req.user.role !== 'admin')
      return res.status(403).json({ message: 'Forbidden' });

    await course.deleteOne();
    res.json({ message: 'Course deleted successfully' });
  } catch (err) {
    console.error('Error in deleteCourse:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
}

/* ──────────────  Helper  ────────────── */
function collectResources(req) {
  const out = [];

  // pdf / images uploaded by multer
  if (req.files?.length) {
    req.files.forEach(f => {
      const t = f.mimetype === 'application/pdf' ? 'pdf' : 'image';
      out.push({ type: t, url: `/uploads/courses/${f.filename}` });
    });
  }

  // YouTube links passed in body (videos field)
  if (req.body.videos) {
    const vids = Array.isArray(req.body.videos) ? req.body.videos : [req.body.videos];
    vids.forEach(v => {
      if (YT_REGEX.test(v)) out.push({ type: 'video', url: v });
    });
  }

  // Text content passed in body (texts field)
  if (req.body.texts) {
    const texts = Array.isArray(req.body.texts) ? req.body.texts : [req.body.texts];
    texts.forEach(text => {
      if (text && text.trim()) {
        out.push({ type: 'text', url: text.trim() });
      }
    });
  }

  return out;
}

module.exports = {
  getAllCourses,
  getCourseById,
  getCoursesByClassId,  // Add this export
  getCoursesBySubjectId,
  createCourse,
  updateCourse,
  deleteCourse
};
