const Timetable = require('../models/Timetable');

/* ─────────────── Public (all roles) ─────────────── */

// GET /api/timetables?class_id=…&day=…
exports.listTimetables = async (req, res) => {
  const filter = {};
  if (req.query.class_id) filter.class_id = req.query.class_id;
  if (req.query.day)      filter.day      = req.query.day;
  const data = await Timetable.find(filter).sort({ day: 1 });
  res.json(data);
};

/* ─────────────── Teacher / Admin ─────────────── */

// POST /api/timetables
exports.createTimetable = async (req, res) => {
  try {
    const tt = await Timetable.create(req.body);
    res.status(201).json(tt);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

// PUT /api/timetables/:id
exports.updateTimetable = async (req, res) => {
  try {
    const tt = await Timetable.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );
    if (!tt) return res.status(404).json({ message: 'Timetable not found' });
    res.json(tt);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

// DELETE /api/timetables/:id
exports.deleteTimetable = async (req, res) => {
  const tt = await Timetable.findByIdAndDelete(req.params.id);
  if (!tt) return res.status(404).json({ message: 'Timetable not found' });
  res.json({ message: 'Deleted' });
};
