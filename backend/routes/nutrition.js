const express = require('express');
const auth = require('../middleware/auth');
const Nutrition = require('../models/Nutrition');
const router = express.Router();

// Sync nutrition data
router.post('/sync', auth, async (req, res) => {
  try {
    const { date, foods, waterMl } = req.body;

    const nutrition = await Nutrition.findOneAndUpdate(
      { userId: req.user._id, date },
      {
        userId: req.user._id,
        date,
        foods: foods || [],
        waterMl: waterMl || 0,
      },
      { upsert: true, new: true }
    );

    res.json(nutrition);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// Get nutrition history
router.get('/history', auth, async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    const query = { userId: req.user._id };

    if (startDate || endDate) {
      query.date = {};
      if (startDate) query.date.$gte = startDate;
      if (endDate) query.date.$lte = endDate;
    }

    const nutrition = await Nutrition.find(query).sort({ date: -1 });
    res.json(nutrition);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

module.exports = router;

