const Notice = require('../models/Notice');
const mongoose = require('mongoose');

/* ────────────── PUBLIC (everyone) ────────────── */

// GET /api/noticeboard
exports.listNotices = async (req, res) => {
  try {
    const filter = req.query.type ? { type: req.query.type } : {};
    const notices = await Notice.find(filter).sort('-date').populate('class_ids', 'name');
    res.json(notices);
  } catch (err) {
    console.error('Error in listNotices:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
};

// GET /api/noticeboard/class/:classId
exports.getNoticesByClassId = async (req, res) => {
  try {
    const { classId } = req.params;
    
    console.log('Searching for notices with class_id:', classId); // Debug log
    
    // Validate ObjectId format
    if (!mongoose.Types.ObjectId.isValid(classId)) {
      return res.status(400).json({ message: 'Invalid class ID format' });
    }
    
    // Try multiple query approaches
    const notices = await Notice.find({ 
      $or: [
        { class_ids: classId },
        { class_ids: { $in: [classId] } }
      ]
    })
    .sort('-date')
    .populate('class_ids', 'name');
    
    console.log('Found notices:', notices.length); // Debug log
    
    res.json(notices);
  } catch (err) {
    console.error('Error in getNoticesByClassId:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
};

/* ────────────── TEACHER / ADMIN ────────────── */

// POST /api/noticeboard
exports.createNotice = async (req, res) => {
  try {
    const notice = await Notice.create(req.body);
    res.status(201).json(notice);
  } catch (err) {
    console.error('Error in createNotice:', err);
    res.status(400).json({ message: err.message });
  }
};

// PUT /api/noticeboard/:id
exports.updateNotice = async (req, res) => {
  try {
    const notice = await Notice.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );
    if (!notice) return res.status(404).json({ message: 'Notice not found' });
    res.json(notice);
  } catch (err) {
    console.error('Error in updateNotice:', err);
    res.status(400).json({ message: err.message });
  }
};

// DELETE /api/noticeboard/:id
exports.deleteNotice = async (req, res) => {
  try {
    const notice = await Notice.findByIdAndDelete(req.params.id);
    if (!notice) return res.status(404).json({ message: 'Notice not found' });
    res.json({ message: 'Deleted' });
  } catch (err) {
    console.error('Error in deleteNotice:', err);
    res.status(500).json({ message: 'Server Error', error: err.message });
  }
};
