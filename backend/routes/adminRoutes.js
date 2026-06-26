const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/auth');
const {
  getStats,
  getUsers,
  getUserDetails,
  verifyProfile,
  rejectProfile,
  blockUser,
  unblockUser,
  deleteUser,
  getProposals,
  deleteProposal,
  getReports,
  resolveReport,
  deleteReport,
  sendAnnouncement,
  getAnalytics
} = require('../controllers/adminController');

// Admin role check middleware
const isAdmin = (req, res, next) => {
  if (req.user && req.user.role === 'Admin') {
    next();
  } else {
    res.status(403).json({ success: false, message: 'Access denied: Administrative privileges required' });
  }
};

// Apply auth protection & admin check to all admin routes
router.use(protect);
router.use(isAdmin);

// Stats route
router.get('/stats', getStats);

// Users management
router.get('/users', getUsers);
router.get('/users/:id', getUserDetails);
router.put('/users/:id/verify', verifyProfile);
router.put('/users/:id/reject', rejectProfile);
router.put('/users/:id/block', blockUser);
router.put('/users/:id/unblock', unblockUser);
router.delete('/users/:id', deleteUser);

// Proposal monitoring
router.get('/proposals', getProposals);
router.delete('/proposals/:id', deleteProposal);

// Reports management
router.get('/reports', getReports);
router.put('/reports/:id/resolve', resolveReport);
router.delete('/reports/:id', deleteReport);

// Announcements management
router.post('/notifications/announcement', sendAnnouncement);

// Analytics
router.get('/analytics', getAnalytics);

module.exports = router;
