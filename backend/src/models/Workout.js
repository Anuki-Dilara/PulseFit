const mongoose = require('mongoose');
const exerciseSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Exercise name is required'],
      trim: true,
      maxlength: 100,
    },
    description: {
      type: String,
      required: [true, 'Exercise description is required'],
      trim: true,
      maxlength: 500,
    },
    sets: {
      type: Number,
      required: true,
      min: 1,
      validate: Number.isInteger,
    },
    repetitions: {
      type: Number,
      default: null,
      min: 1,
      validate: {
        validator: (value) =>
          value === null || Number.isInteger(value),
        message: 'Repetitions must be a whole number',
      },
    },
    durationSeconds: {
      type: Number,
      default: null,
      min: 1,
      validate: {
        validator: (value) =>
          value === null || Number.isInteger(value),
        message: 'Duration must be a whole number',
      },
    },
    restSeconds: {
      type: Number,
      required: true,
      min: 0,
      default: 30,
      validate: Number.isInteger,
    },
  },
  {
    timestamps: false,
  }
);
exerciseSchema.pre('validate', function () {
  const hasRepetitions = this.repetitions != null;
  const hasDuration = this.durationSeconds != null;
  if (hasRepetitions === hasDuration) {
    this.invalidate(
      'repetitions',
      'Provide either repetitions or durationSeconds, but not both.'
    );
  }
});
const workoutSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Workout name is required'],
      trim: true,
      minlength: 2,
      maxlength: 100,
    },
    description: {
      type: String,
      required: [true, 'Workout description is required'],
      trim: true,
      maxlength: 500,
    },
    category: {
      type: String,
      required: true,
      enum: ['cardio', 'strength', 'flexibility', 'fullBody'],
    },
    durationMinutes: {
      type: Number,
      required: true,
      min: 1,
      validate: Number.isInteger,
    },
    difficulty: {
      type: String,
      required: true,
      enum: ['beginner', 'intermediate', 'advanced'],
    },
    equipment: {
      type: [String],
      default: [],
    },
    ownerId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: [true, 'Workout owner is required'],
      immutable: true,
    },
    clientId: {
      type: String,
      trim: true,
      immutable: true,
    },
    exercises: {
      type: [exerciseSchema],
      default: [],
      validate: {
        validator: (exercises) => exercises.length > 0,
        message: 'A workout must contain at least one exercise.',
      },
    },
  },
  {
    timestamps: true,
  }
);
workoutSchema.index(
  { ownerId: 1, clientId: 1 },
  {
    unique: true,
    name: 'ownerId_1_clientId_1',
    partialFilterExpression: {
      ownerId: { $type: 'objectId' },
      clientId: { $type: 'string' },
    },
  }
);
const Workout = mongoose.model('Workout', workoutSchema);
module.exports = Workout;
