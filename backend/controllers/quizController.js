const Quiz = require('../models/Quiz');

/* --------------------------- TEACHER ROUTES --------------------------- */

// POST /api/quizzes
exports.createQuiz = async (req, res) => {
  try {
    const { questions, quiz_time_limit, auto_submit, ...otherFields } = req.body;
    
    // Validate and set default time limits for questions
    const processedQuestions = questions.map(question => ({
      ...question,
      time_limit: question.time_limit || 60 // default 60 seconds per question
    }));
    
    const quiz = await Quiz.create({
      ...otherFields,
      questions: processedQuestions,
      quiz_time_limit: quiz_time_limit || 0, // 0 means no overall time limit
      auto_submit: auto_submit !== undefined ? auto_submit : true,
      teacher_id: req.user.id
    });
    
    res.status(201).json(quiz);
  } catch (err) {
    res.status(400).json({ message: err.message });
  }
};

// GET /api/quizzes
exports.listMyQuizzes = async (req, res) => {
  const filter =
    req.user.role === 'teacher' ? { teacher_id: req.user.id } : {};
  const data = await Quiz.find(filter).sort('-createdAt');
  res.json(data);
};

/* --------------------------- STUDENT ROUTES -------------------------- */

// GET /api/quizzes/class/:classId - New endpoint for students to get quizzes by class ID
exports.getQuizzesByClass = async (req, res) => {
  try {
    const { classId } = req.params;
    
    // Find quizzes for the specified class, excluding answers
    const quizzes = await Quiz.find({ target_class_id: classId })
      .select('-questions.correct_answer -results')
      .populate('teacher_id', 'name')
      .populate('course_id', 'title')
      .sort('-createdAt');
    
    if (!quizzes || quizzes.length === 0) {
      return res.status(404).json({ message: 'No quizzes found for this class' });
    }
    
    res.json(quizzes);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};

// GET /api/quizzes/:id  (returns questions with time limits, hides answers)
exports.getQuizForStudent = async (req, res) => {
  try {
    const quiz = await Quiz.findById(req.params.id).lean();
    if (!quiz) return res.status(404).json({ message: 'Quiz not found' });

    // strip correct answers before sending to student but keep time limits
    quiz.questions = quiz.questions.map(({ question, choices, time_limit }, i) => ({
      index: i,
      question,
      choices,
      time_limit
    }));
    
    // Include quiz-level timer settings
    const response = {
      ...quiz,
      quiz_time_limit: quiz.quiz_time_limit,
      auto_submit: quiz.auto_submit
    };
    
    res.json(response);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};

// POST /api/quizzes/:id/submit
exports.submitQuiz = async (req, res) => {
  try {
    const { answers, time_taken } = req.body; // array of student's answers and time taken
    if (!Array.isArray(answers))
      return res.status(400).json({ message: 'answers must be an array' });

    const quiz = await Quiz.findById(req.params.id);
    if (!quiz) return res.status(404).json({ message: 'Quiz not found' });

    // Check if quiz time limit was exceeded (if set)
    if (quiz.quiz_time_limit > 0 && time_taken > quiz.quiz_time_limit) {
      return res.status(400).json({ 
        message: 'Quiz submission rejected: time limit exceeded',
        time_limit: quiz.quiz_time_limit,
        time_taken: time_taken
      });
    }

    // compute score
    const score = quiz.questions.reduce((sum, q, i) =>
      sum + (q.correct_answer === (answers[i] || null) ? 1 : 0), 0);

    // overwrite or push new result
    const idx = quiz.results.findIndex(r =>
      r.student_id.equals(req.user.id));

    const submission = {
      student_id: req.user.id,
      answers,
      score,
      time_taken: time_taken || 0,
      submitted_at: new Date()
    };

    if (idx >= 0) quiz.results[idx] = submission;
    else quiz.results.push(submission);
    await quiz.save();

    res.json({ 
      message: 'Submitted', 
      score, 
      total: quiz.questions.length,
      time_taken: time_taken || 0
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error' });
  }
};

// PUT /api/quizzes/:id  (teacher can edit only their own quiz)
exports.updateQuiz = async (req, res) => {
  try {
    const quiz = await Quiz.findById(req.params.id);
    if (!quiz) return res.status(404).json({ message: 'Quiz not found' });

    const ownsQuiz = quiz.teacher_id.equals(req.user.id);
    if (!ownsQuiz && req.user.role !== 'admin')
      return res.status(403).json({ message: 'Forbidden' });

    // whitelist editable fields including timer fields
    const allowed = [
      'title',
      'questions',
      'target_class_id',
      'course_id',
      'due_date',
      'quiz_time_limit',
      'auto_submit'
    ];
    
    allowed.forEach(key => {
      if (req.body[key] !== undefined) {
        if (key === 'questions' && Array.isArray(req.body[key])) {
          // Process questions to ensure time_limit is set
          quiz[key] = req.body[key].map(question => ({
            ...question,
            time_limit: question.time_limit || 60
          }));
        } else {
          quiz[key] = req.body[key];
        }
      }
    });

    await quiz.save();
    res.json(quiz); // return updated doc
  } catch (err) {
    console.error(err);
    res.status(400).json({ message: err.message });
  }
};
