const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema({
  email: {
    type: String,
    required: true,
    unique: true,
    lowercase: true,
    trim: true,
  },
  password: {
    type: String,
    required: true,
    minlength: 6,
  },
  userName: {
    type: String,
    default: 'User',
  },
  profile: {
    age: Number,
    gender: String,
    nationality: String,
    dateOfBirth: String,
    phoneNumber: String,
    address: String,
    profilePicturePath: String,
  },
  nutritionPreferences: {
    goal: String,
    activityLevel: String,
    dailyCalories: Number,
    dailyHydrationMl: Number,
    height: Number,
    weight: Number,
  },
  fitnessPreferences: {
    trainingType: String,
    level: String,
    timePerDayMins: Number,
    daysPerWeek: Number,
    equipment: String,
    fitnessFocus: [String],
  },
  reminders: {
    sleepEnabled: { type: Boolean, default: false },
    fitnessEnabled: { type: Boolean, default: false },
    nutritionEnabled: { type: Boolean, default: false },
    lastAppUsage: { type: Date, default: Date.now },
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

// Hash password before saving
userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  this.password = await bcrypt.hash(this.password, 10);
  next();
});

// Update timestamp
userSchema.pre('save', function (next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('User', userSchema);

