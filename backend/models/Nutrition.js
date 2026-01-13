const mongoose = require('mongoose');

const foodEntrySchema = new mongoose.Schema({
  id: String,
  name: String,
  kcal: Number,
  protein: Number,
  carbs: Number,
  fat: Number,
  imagePath: String,
  date: Date,
});

const nutritionSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  date: {
    type: String,
    required: true,
  },
  foods: [foodEntrySchema],
  waterMl: {
    type: Number,
    default: 0,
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

nutritionSchema.index({ userId: 1, date: 1 }, { unique: true });
nutritionSchema.pre('save', function (next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('Nutrition', nutritionSchema);

