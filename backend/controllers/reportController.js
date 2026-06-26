const Report = require('../models/Report');
const User = require('../models/User');

// @desc    Report a user
// @route   POST /api/reports
// @access  Private
exports.createReport = async (req, res) => {
  try {
    const { reportedUserId, reason, description } = req.body;

    if (!reportedUserId || !reason) {
      return res.status(400).json({ success: false, message: 'Reported User ID and reason are required' });
    }

    // Check if reported user exists
    const userExists = await User.findById(reportedUserId);
    if (!userExists) {
      return res.status(404).json({ success: false, message: 'Reported user not found' });
    }

    // Create report
    const report = await Report.create({
      reportedUserId,
      reportedByUserId: req.user.id,
      reason,
      description: description || ''
    });

    res.status(201).json({
      success: true,
      message: 'Report submitted successfully. We will review it within 24 hours.',
      data: report
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};
