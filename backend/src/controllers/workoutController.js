const mongoose = require('mongoose');
const Workout = require('../models/Workout');
const allowedFields = [
  'name',
  'description',
  'category',
  'durationMinutes',
  'difficulty',
  'equipment',
  'exercises',
  'clientId',
];
const getWorkoutData = (body) => {
  const workoutData = {};
  for (const field of allowedFields) {
    if (Object.prototype.hasOwnProperty.call(body, field)) {
      workoutData[field] = body[field];
    }
  }
  return workoutData;
};
const handleControllerError = (res, error) => {
  console.error('Workout controller error:', error.message);
  if (
    error.name === 'ValidationError' ||
    error.name === 'CastError'
  ) {
    return res.status(400).json({
      success: false,
      message: 'Invalid workout data.',
      errors: error.message,
    });
  }
  if (error.code === 11000) {
    return res.status(409).json({
      success: false,
      message: 'A duplicate workout record was detected.',
    });
  }
  return res.status(500).json({
    success: false,
    message: 'An internal server error occurred.',
  });
};
const createWorkout = async (req, res) => {
  try {
    if (!req.body || typeof req.body !== 'object' || Array.isArray(req.body)) {
      return res.status(400).json({
        success: false,
        message: 'A valid workout object is required.',
      });
    }

   const workoutData = getWorkoutData(req.body);
  const ownerId = req.user._id;
  const clientId =
  typeof req.body.clientId === 'string'
    ? req.body.clientId.trim()
    : '';

// Assign ownership using the verified JWT user.
workoutData.ownerId = ownerId;
    // Check whether this offline workout was already uploaded.
    if (clientId) {
      const existingWorkout = await Workout.findOne({
        ownerId,
        clientId,
      });
      if (existingWorkout) {
        return res.status(200).json({
          success: true,
          message: 'Workout was already synchronised.',
          data: existingWorkout,
        });
      }

      workoutData.clientId = clientId;
    }

    try {
      const workout = await Workout.create(workoutData);

      return res.status(201).json({
        success: true,
        message: 'Workout created successfully.',
        data: workout,
      });
    } catch (error) {
      // Handle two upload requests arriving at nearly the same time.
      if (error.code === 11000 && clientId) {
        const existingWorkout = await Workout.findOne({
        ownerId,
        clientId,
      });
        if (existingWorkout) {
          return res.status(200).json({
            success: true,
            message: 'Workout was already synchronised.',
            data: existingWorkout,
          });
        }
      }

      throw error;
    }
  } catch (error) {
    return handleControllerError(res, error);
  }
};
const getAllWorkouts = async (req, res) => {
  try {
    const workouts = await Workout.find({
      ownerId: req.user._id,
    }).sort({ createdAt: -1 });
    return res.status(200).json({
      success: true,
      count: workouts.length,
      data: workouts,
    });
  } catch (error) {
    return handleControllerError(res, error);
  }
};
const getWorkoutById = async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid workout ID.',
      });
    }
    const workout = await Workout.findOne({
      _id: id,
      ownerId: req.user._id,
    });
    if (!workout) {
      return res.status(404).json({
        success: false,
        message: 'Workout not found.',
      });
    }
    return res.status(200).json({
      success: true,
      data: workout,
    });
  } catch (error) {
    return handleControllerError(res, error);
  }
};
const updateWorkout = async (req, res) => {
  try {
    const { id } = req.params;
    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid workout ID.',
      });
    }
    if (!req.body || typeof req.body !== 'object' || Array.isArray(req.body)) {
      return res.status(400).json({
        success: false,
        message: 'A valid workout object is required.',
      });
    }
    const workoutData = getWorkoutData(req.body);
    delete workoutData.clientId;
    if (Object.keys(workoutData).length === 0) {
      return res.status(400).json({
        success: false,
        message: 'No valid workout fields were provided.',
      });
    }
    const workout = await Workout.findOne({
      _id: id,
      ownerId: req.user._id,
    });
    if (!workout) {
      return res.status(404).json({
        success: false,
        message: 'Workout not found.',
      });
    }
    Object.assign(workout, workoutData);
    await workout.save();
    return res.status(200).json({
      success: true,
      message: 'Workout updated successfully.',
      data: workout,
    });
  } catch (error) {
    return handleControllerError(res, error);
  }
};
const deleteWorkout = async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid workout ID.',
      });
    }

    const workout = await Workout.findOneAndDelete({
      _id: id,
      ownerId: req.user._id,
    });

    if (!workout) {
      return res.status(404).json({
        success: false,
        message: 'Workout not found.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Workout deleted successfully.',
    });
  } catch (error) {
    return handleControllerError(res, error);
  }
};
module.exports = {
  createWorkout,
  getAllWorkouts,
  getWorkoutById,
  updateWorkout,
  deleteWorkout,
};
