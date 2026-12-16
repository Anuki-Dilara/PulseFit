
const mongoose = require('mongoose');

const workoutSessionSchema = new mongoose.Schema(
  {
    ownerId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      immutable: true,
    },
    sessionUid: {
      type: String,
      required: true,
      trim: true,
      immutable: true,
    },
    workoutId: {
      type: String,
      required: true,
    },
    workoutName: {
      type: String,
      required: true,
      trim: true,
    },
    category: {
      type: String,
      required: true,
      enum: ['cardio', 'strength', 'flexibility', 'fullBody'],
    },
    difficulty: {
      type: String,
      required: true,
      enum: ['beginner', 'intermediate', 'advanced'],
    },
    completedAt: {
      type: Date,
      required: true,
    },
    durationSeconds: {
      type: Number,
      required: true,
      min: 0,
      validate: Number.isInteger,
    },
    completedExerciseCount: {
      type: Number,
      required: true,
      min: 0,
      validate: Number.isInteger,
    },
    totalExerciseCount: {
      type: Number,
      required: true,
      min: 0,
      validate: Number.isInteger,
    },
  },
  {
    timestamps: true,
  }
);

workoutSessionSchema.index(
  { ownerId: 1, sessionUid: 1 },
  {
    unique: true,
    name: 'ownerId_1_sessionUid_1',
  }
);

const WorkoutSession = mongoose.model(
  'WorkoutSession',
  workoutSessionSchema
);

module.exports = WorkoutSession;
