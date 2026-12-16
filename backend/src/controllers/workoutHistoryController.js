
const WorkoutSession = require('../models/WorkoutSession');

const handleControllerError = (res, error) => {
  console.error('Workout history controller error:', error.message);

  if (
    error.name === 'ValidationError' ||
    error.name === 'CastError'
  ) {
    return res.status(400).json({
      success: false,
      message: 'Invalid workout history data.',
    });
  }

  return res.status(500).json({
    success: false,
    message: 'An internal server error occurred.',
  });
};
const createWorkoutSession = async (req, res) => {
  try {
    if (
      !req.body ||
      typeof req.body !== 'object' ||
      Array.isArray(req.body)
    ) {
      return res.status(400).json({
        success: false,
        message: 'A valid workout session is required.',
      });
    }

    const {
      sessionUid,
      workoutId,
      workoutName,
      category,
      difficulty,
      completedAt,
      durationSeconds,
      completedExerciseCount,
      totalExerciseCount,
    } = req.body;

    if (
      typeof sessionUid !== 'string' ||
      !sessionUid.trim()
    ) {
      return res.status(400).json({
        success: false,
        message: 'A valid session ID is required.',
      });
    }

    const sessionData = {
      ownerId: req.user._id,
      sessionUid: sessionUid.trim(),
      workoutId,
      workoutName,
      category,
      difficulty,
      completedAt,
      durationSeconds,
      completedExerciseCount,
      totalExerciseCount,
    };

    const existingSession = await WorkoutSession.findOne({
      ownerId: req.user._id,
      sessionUid: sessionData.sessionUid,
    });

    if (existingSession) {
      return res.status(200).json({
        success: true,
        message: 'Workout session was already synchronised.',
        data: existingSession,
      });
    }

    try {
      const session = await WorkoutSession.create(sessionData);

      return res.status(201).json({
        success: true,
        message: 'Workout session saved successfully.',
        data: session,
      });
    } catch (error) {
      if (error.code === 11000) {
        const existing = await WorkoutSession.findOne({
          ownerId: req.user._id,
          sessionUid: sessionData.sessionUid,
        });

        if (existing) {
          return res.status(200).json({
            success: true,
            message: 'Workout session was already synchronised.',
            data: existing,
          });
        }
      }

      throw error;
    }
  } catch (error) {
    return handleControllerError(res, error);
  }
};

const getWorkoutSessions = async (req, res) => {
  try {
    const sessions = await WorkoutSession.find({
      ownerId: req.user._id,
    }).sort({ completedAt: -1 });

    return res.status(200).json({
      success: true,
      count: sessions.length,
      data: sessions,
    });
  } catch (error) {
    return handleControllerError(res, error);
  }
};

module.exports = {
  createWorkoutSession,
  getWorkoutSessions,
};
