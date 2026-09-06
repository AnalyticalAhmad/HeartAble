const express = require('express');
const router = express.Router();
const {
  setupProfile,
  setupDisability,
  setupPreferences,
  setupPrivacy,
  uploadPhoto,
  getSuggestedProfiles,
  getProfileByUserId,
  expressInterest,
  cancelInterest,
  unfriendUser,
  updateName
} = require('../controllers/profileController');
const { protect } = require('../middleware/auth');
const upload = require('../middleware/upload');

router.put('/name', protect, updateName);
router.post('/setup', protect, setupProfile);
router.post('/disability', protect, setupDisability);
router.post('/preferences', protect, setupPreferences);
router.post('/privacy', protect, setupPrivacy);
router.post('/photo', protect, upload.single('photo'), uploadPhoto);
router.get('/suggested', protect, getSuggestedProfiles);
router.get('/user/:userId', protect, getProfileByUserId);
router.post('/interest', protect, expressInterest);
router.delete('/interest/:receiverId', protect, cancelInterest);
router.delete('/unfriend/:userId', protect, unfriendUser);

module.exports = router;
