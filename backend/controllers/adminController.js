const User = require('../models/User');
const Profile = require('../models/Profile');
const DisabilityInfo = require('../models/DisabilityInfo');
const PartnerPreferences = require('../models/PartnerPreferences');
const PrivacySettings = require('../models/PrivacySettings');
const Proposal = require('../models/Proposal');
const Report = require('../models/Report');
const Notification = require('../models/Notification');
const Conversation = require('../models/Conversation');
const Message = require('../models/Message');

// @desc    Get dashboard statistics overview
// @route   GET /api/admin/stats
// @access  Private/Admin
exports.getStats = async (req, res) => {
  try {
    const totalUsers = await User.countDocuments({ role: 'User' });
    const pendingProfiles = await User.countDocuments({ role: 'User', verificationStatus: 'Pending' });
    const approvedProfiles = await User.countDocuments({ role: 'User', verificationStatus: 'Verified' });
    const rejectedProfiles = await User.countDocuments({ role: 'User', verificationStatus: 'Rejected' });
    const totalProposals = await Proposal.countDocuments({});
    const activeUsers = await User.countDocuments({ role: 'User', accountStatus: 'Active' });
    const totalReports = await Report.countDocuments({ status: 'Pending' });

    res.status(200).json({
      success: true,
      data: {
        totalUsers,
        pendingProfiles,
        approvedProfiles,
        rejectedProfiles,
        totalProposals,
        activeUsers,
        totalReports
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all users with search and filter
// @route   GET /api/admin/users
// @access  Private/Admin
exports.getUsers = async (req, res) => {
  try {
    const { search, status, accountStatus } = req.query;
    let query = { role: 'User' };

    if (status) {
      query.verificationStatus = status;
    }

    if (accountStatus) {
      query.accountStatus = accountStatus;
    }

    if (search) {
      query.$or = [
        { fullName: { $regex: search, $options: 'i' } },
        { email: { $regex: search, $options: 'i' } },
        { mobileNumber: { $regex: search, $options: 'i' } }
      ];
    }

    const users = await User.find(query).sort({ createdDate: -1 });

    // Fetch and bind profiles for each user
    const usersWithProfiles = await Promise.all(
      users.map(async (user) => {
        const profile = await Profile.findOne({ userId: user._id });
        const disability = await DisabilityInfo.findOne({ userId: user._id });
        return {
          user,
          profile,
          disability
        };
      })
    );

    res.status(200).json({
      success: true,
      count: usersWithProfiles.length,
      data: usersWithProfiles
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get complete user details by ID
// @route   GET /api/admin/users/:id
// @access  Private/Admin
exports.getUserDetails = async (req, res) => {
  try {
    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    const profile = await Profile.findOne({ userId: user._id });
    const disability = await DisabilityInfo.findOne({ userId: user._id });
    const preferences = await PartnerPreferences.findOne({ userId: user._id });
    const privacy = await PrivacySettings.findOne({ userId: user._id });

    res.status(200).json({
      success: true,
      data: {
        user,
        profile,
        disability,
        preferences,
        privacy
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Approve/Verify user profile
// @route   PUT /api/admin/users/:id/verify
// @access  Private/Admin
exports.verifyProfile = async (req, res) => {
  try {
    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    user.verificationStatus = 'Verified';
    await user.save();

    // Also update isVerified in Profile if profile exists
    await Profile.findOneAndUpdate({ userId: user._id }, { isVerified: true });

    // Send notification
    await Notification.create({
      userId: user._id,
      title: 'Profile Approved 💖',
      message: 'Congratulations! Your profile has been reviewed and approved by the admin. You can now access all features of HeartAble.'
    });

    if (req.io) {
      req.io.to(user._id.toString()).emit('profileVerified', { isVerified: true });
    }

    res.status(200).json({
      success: true,
      message: 'Profile approved successfully',
      data: user
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Reject user profile
// @route   PUT /api/admin/users/:id/reject
// @access  Private/Admin
exports.rejectProfile = async (req, res) => {
  try {
    const { reason } = req.body;
    if (!reason) {
      return res.status(400).json({ success: false, message: 'Please provide a reason for rejection' });
    }

    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    user.verificationStatus = 'Rejected';
    await user.save();

    // Update Profile isVerified to false
    await Profile.findOneAndUpdate({ userId: user._id }, { isVerified: false });

    // Send notification with rejection reason
    await Notification.create({
      userId: user._id,
      title: 'Profile Revision Required ⚠️',
      message: `Your profile details require revision. Reason: "${reason}". Please edit your details and resubmit for verification.`
    });

    if (req.io) {
      req.io.to(user._id.toString()).emit('profileRejected', { reason });
    }

    res.status(200).json({
      success: true,
      message: 'Profile rejected successfully',
      data: user
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Block user
// @route   PUT /api/admin/users/:id/block
// @access  Private/Admin
exports.blockUser = async (req, res) => {
  try {
    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    user.accountStatus = 'Blocked';
    await user.save();

    res.status(200).json({
      success: true,
      message: 'User blocked successfully',
      data: user
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Unblock user
// @route   PUT /api/admin/users/:id/unblock
// @access  Private/Admin
exports.unblockUser = async (req, res) => {
  try {
    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    user.accountStatus = 'Active';
    await user.save();

    res.status(200).json({
      success: true,
      message: 'User unblocked successfully',
      data: user
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Delete user completely from the platform
// @route   DELETE /api/admin/users/:id
// @access  Private/Admin
exports.deleteUser = async (req, res) => {
  try {
    const userId = req.params.id;
    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    // Delete related schemas
    await User.findByIdAndDelete(userId);
    await Profile.findOneAndDelete({ userId });
    await DisabilityInfo.findOneAndDelete({ userId });
    await PartnerPreferences.findOneAndDelete({ userId });
    await PrivacySettings.findOneAndDelete({ userId });
    await Notification.deleteMany({ userId });

    // Clean up proposals
    await Proposal.deleteMany({
      $or: [{ senderId: userId }, { receiverId: userId }]
    });

    // Clean up reports where this user is reporting or being reported
    await Report.deleteMany({
      $or: [{ reportedUserId: userId }, { reportedByUserId: userId }]
    });

    // Clean up chats
    const userConversations = await Conversation.find({
      participants: userId
    });

    for (let convo of userConversations) {
      await Message.deleteMany({ conversationId: convo._id });
      await Conversation.findByIdAndDelete(convo._id);
    }

    res.status(200).json({
      success: true,
      message: 'User and all related records deleted successfully'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all proposals (Monitoring)
// @route   GET /api/admin/proposals
// @access  Private/Admin
exports.getProposals = async (req, res) => {
  try {
    const proposals = await Proposal.find()
      .populate('senderId', 'fullName email mobileNumber')
      .populate('receiverId', 'fullName email mobileNumber')
      .sort({ createdDate: -1 });

    res.status(200).json({
      success: true,
      count: proposals.length,
      data: proposals
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Delete/Remove proposal (Spam control)
// @route   DELETE /api/admin/proposals/:id
// @access  Private/Admin
exports.deleteProposal = async (req, res) => {
  try {
    const proposal = await Proposal.findByIdAndDelete(req.params.id);
    if (!proposal) {
      return res.status(404).json({ success: false, message: 'Proposal not found' });
    }

    res.status(200).json({
      success: true,
      message: 'Proposal deleted successfully'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all reports
// @route   GET /api/admin/reports
// @access  Private/Admin
exports.getReports = async (req, res) => {
  try {
    const reports = await Report.find()
      .populate('reportedUserId', 'fullName email mobileNumber accountStatus')
      .populate('reportedByUserId', 'fullName email mobileNumber')
      .sort({ createdDate: -1 });

    res.status(200).json({
      success: true,
      count: reports.length,
      data: reports
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Resolve a report
// @route   PUT /api/admin/reports/:id/resolve
// @access  Private/Admin
exports.resolveReport = async (req, res) => {
  try {
    const report = await Report.findById(req.params.id);
    if (!report) {
      return res.status(404).json({ success: false, message: 'Report not found' });
    }

    report.status = 'Resolved';
    await report.save();

    res.status(200).json({
      success: true,
      message: 'Report resolved successfully',
      data: report
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Delete/Dismiss report
// @route   DELETE /api/admin/reports/:id
// @access  Private/Admin
exports.deleteReport = async (req, res) => {
  try {
    const report = await Report.findByIdAndDelete(req.params.id);
    if (!report) {
      return res.status(404).json({ success: false, message: 'Report not found' });
    }

    res.status(200).json({
      success: true,
      message: 'Report dismissed/deleted successfully'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Send announcement to all users
// @route   POST /api/admin/notifications/announcement
// @access  Private/Admin
exports.sendAnnouncement = async (req, res) => {
  try {
    const { title, message } = req.body;
    if (!title || !message) {
      return res.status(400).json({ success: false, message: 'Please provide title and message' });
    }

    // Get all standard users
    const users = await User.find({ role: 'User' });

    // Create notifications in batch
    const notifications = users.map((user) => ({
      userId: user._id,
      title: `📢 Announcement: ${title}`,
      message: message,
      readStatus: false
    }));

    await Notification.insertMany(notifications);

    res.status(200).json({
      success: true,
      message: `Announcement successfully broadcasted to ${users.length} users`
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get detailed statistics and analytics
// @route   GET /api/admin/analytics
// @access  Private/Admin
exports.getAnalytics = async (req, res) => {
  try {
    // 1. Verification status breakout
    const verificationBreakdown = await User.aggregate([
      { $match: { role: 'User' } },
      { $group: { _id: '$verificationStatus', count: { $sum: 1 } } }
    ]);

    // 2. Proposal status breakout
    const proposalBreakdown = await Proposal.aggregate([
      { $group: { _id: '$status', count: { $sum: 1 } } }
    ]);

    // 3. User monthly growth (last 6 months)
    const sixMonthsAgo = new Date();
    sixMonthsAgo.setMonth(sixMonthsAgo.getMonth() - 5);
    sixMonthsAgo.setDate(1);
    sixMonthsAgo.setHours(0, 0, 0, 0);

    const userGrowth = await User.aggregate([
      {
        $match: {
          role: 'User',
          createdDate: { $gte: sixMonthsAgo }
        }
      },
      {
        $group: {
          _id: {
            year: { $year: '$createdDate' },
            month: { $month: '$createdDate' }
          },
          count: { $sum: 1 }
        }
      },
      { $sort: { '_id.year': 1, '_id.month': 1 } }
    ]);

    // 4. Report status counts
    const totalReports = await Report.countDocuments({});
    const resolvedReports = await Report.countDocuments({ status: 'Resolved' });
    const pendingReports = await Report.countDocuments({ status: 'Pending' });

    res.status(200).json({
      success: true,
      data: {
        verification: verificationBreakdown,
        proposals: proposalBreakdown,
        userGrowth,
        reports: {
          total: totalReports,
          resolved: resolvedReports,
          pending: pendingReports
        }
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};
