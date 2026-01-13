const express = require('express');
const auth = require('../middleware/auth');
const Sleep = require('../models/Sleep');
const router = express.Router();

// Sync sleep data
router.post('/sync', auth, async (req, res) => {
  try {
    const { sleepByDate, dailySleepRequirement } = req.body;

    const sleep = await Sleep.findOneAndUpdate(
      { userId: req.user._id },
      {
        userId: req.user._id,
        sleepByDate: sleepByDate || {},
        dailySleepRequirement: dailySleepRequirement || 8.0,
      },
      { upsert: true, new: true }
    );

    res.json(sleep);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// Get sleep history
router.get('/history', auth, async (req, res) => {
  try {
    const sleep = await Sleep.findOne({ userId: req.user._id });
    res.json(sleep || {});
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;

