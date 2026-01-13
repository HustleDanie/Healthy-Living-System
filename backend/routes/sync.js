const express = require('express');
const auth = require('../middleware/auth');
const Nutrition = require('../models/Nutrition');
const Fitness = require('../models/Fitness');
const Sleep = require('../models/Sleep');
const router = express.Router();

// Sync all data
router.post('/all', auth, async (req, res) => {
  try {
    const { nutrition, fitness, sleep, profile, preferences } = req.body;

    // Update user profile and preferences
    const User = require('../models/User');
    if (profile || preferences) {
      await User.findByIdAndUpdate(req.user._id, {
        $set: {
          ...profile,
          ...preferences,
        },
      });
    }

    // Sync nutrition
    if (nutrition) {
      for (const [date, data] of Object.entries(nutrition)) {
        await Nutrition.findOneAndUpdate(
          { userId: req.user._id, date },
          {
            userId: req.user._id,
            date,
            foods: data.foods || [],
            waterMl: data.waterMl || 0,
          },
          { upsert: true }
        );
      }
    }

    // Sync fitness
    if (fitness) {
      await Fitness.findOneAndUpdate(
        { userId: req.user._id },
        {
          userId: req.user._id,
          weeklyWorkoutPlan: fitness.weeklyWorkoutPlan || {},
          scheduleTitles: fitness.scheduleTitles || {},
          workoutDoneByDate: fitness.workoutDoneByDate || {},
          dailyRoutines: fitness.dailyRoutines || {},
        },
        { upsert: true }
      );
    }

    // Sync sleep
    if (sleep) {
      await Sleep.findOneAndUpdate(
        { userId: req.user._id },
        {
          userId: req.user._id,
          sleepByDate: sleep.sleepByDate || {},
          dailySleepRequirement: sleep.dailySleepRequirement || 8.0,
        },
        { upsert: true }
      );
    }

    res.json({ message: 'All data synced successfully' });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// Get all data
router.get('/all', auth, async (req, res) => {
  try {
    const User = require('../models/User');
    const user = await User.findById(req.user._id).select('-password');
    
    const nutrition = await Nutrition.find({ userId: req.user._id });
    const fitness = await Fitness.findOne({ userId: req.user._id });
    const sleep = await Sleep.findOne({ userId: req.user._id });

    res.json({
      profile: user?.profile || {},
      nutritionPreferences: user?.nutritionPreferences || {},
      fitnessPreferences: user?.fitnessPreferences || {},
      reminders: user?.reminders || {},
      nutrition: nutrition.reduce((acc, n) => {
        acc[n.date] = { foods: n.foods, waterMl: n.waterMl };
        return acc;
      }, {}),
      fitness: fitness || {},
      sleep: sleep || {},
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;

