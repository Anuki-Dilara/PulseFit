
const express = require('express');
const protect = require('../middleware/authMiddleware');

const {
  createWorkoutSession,
  getWorkoutSessions,
} = require('../controllers/workoutHistoryController');

const router = express.Router();

router.use(protect);

router.route('/')
  .post(createWorkoutSession)
  .get(getWorkoutSessions);

module.exports = router;
