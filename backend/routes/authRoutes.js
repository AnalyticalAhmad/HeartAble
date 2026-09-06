const express = require('express');
const router = express.Router();
const { register, login, googleLogin, appleLogin, refresh, logout, deleteAccount, getMe, registerDeviceToken, removeDeviceToken, updateOnboardingProgress } = require('../controllers/authController');
const { protect } = require('../middleware/auth');

router.post('/register', register);
router.post('/login', login);
router.post('/google', googleLogin);
router.post('/apple', appleLogin);
router.post('/refresh', refresh);
router.post('/logout', protect, logout);
router.delete('/account', protect, deleteAccount);
router.get('/me', protect, getMe);
router.post('/device-token', protect, registerDeviceToken);
router.delete('/device-token', protect, removeDeviceToken);
router.put('/onboarding-progress', protect, updateOnboardingProgress);

module.exports = router;
