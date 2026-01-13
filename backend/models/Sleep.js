const mongoose = require('mongoose');

const sleepSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  sleepByDate: {
    type: Map,
    of: Number,
    default: {},
  },
  dailySleepRequirement: {
    type: Number,
    default: 8.0,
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

sleepSchema.index({ userId: 1 }, { unique: true });
sleepSchema.pre('save', function (next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('Sleep', sleepSchema);

