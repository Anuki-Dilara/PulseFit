
const express = require('express');
const protect = require('../middleware/authMiddleware');
const {
  createWorkout,
  getAllWorkouts,
  getWorkoutById,
  updateWorkout,
  deleteWorkout,
} = require('../controllers/workoutController');

const router = express.Router();
router.use(protect);

router.route('/')
  .post(createWorkout)
  .get(getAllWorkouts);

router.route('/:id')
  .get(getWorkoutById)
  .put(updateWorkout)
  .delete(deleteWorkout);

module.exports = router;
