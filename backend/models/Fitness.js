const mongoose = require('mongoose');

const fitnessSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  weeklyWorkoutPlan: {
    type: Map,
    of: [String],
    default: {},
  },
  scheduleTitles: {
    type: Map,
    of: String,
    default: {},
  },
  workoutDoneByDate: {
    type: Map,
    of: Boolean,
    default: {},
  },
  dailyRoutines: {
    type: Map,
    of: String,
    default: {},
  },
  createdAt: {
    type: Date,
    default: Date.now,
  },
  updatedAt: {
    type: Date,
    default: Date.now,
  },
});

fitnessSchema.index({ userId: 1 }, { unique: true });
fitnessSchema.pre('save', function (next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('Fitness', fitnessSchema);

