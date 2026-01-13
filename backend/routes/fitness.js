const express = require('express');
const auth = require('../middleware/auth');
const Fitness = require('../models/Fitness');
const router = express.Router();

// Sync fitness data
router.post('/sync', auth, async (req, res) => {
  try {
    const { weeklyWorkoutPlan, scheduleTitles, workoutDoneByDate, dailyRoutines } = req.body;

    const fitness = await Fitness.findOneAndUpdate(
      { userId: req.user._id },
      {
        userId: req.user._id,
        weeklyWorkoutPlan: weeklyWorkoutPlan || {},
        scheduleTitles: scheduleTitles || {},
        workoutDoneByDate: workoutDoneByDate || {},
        dailyRoutines: dailyRoutines || {},
      },
      { upsert: true, new: true }
    );

    res.json(fitness);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// Get fitness history
router.get('/history', auth, async (req, res) => {
  try {
    const fitness = await Fitness.findOne({ userId: req.user._id });
    res.json(fitness || {});
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;

