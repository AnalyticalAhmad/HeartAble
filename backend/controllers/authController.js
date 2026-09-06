const User = require('../models/User');
const Profile = require('../models/Profile');
const PrivacySettings = require('../models/PrivacySettings');
const DisabilityInfo = require('../models/DisabilityInfo');
const PartnerPreferences = require('../models/PartnerPreferences');
const Proposal = require('../models/Proposal');
const Interest = require('../models/Interest');
const Report = require('../models/Report');
const Notification = require('../models/Notification');
const Conversation = require('../models/Conversation');
const Message = require('../models/Message');
const fs = require('fs');
const path = require('path');
const jwt = require('jsonwebtoken');
const DeviceToken = require('../models/DeviceToken');

const jwtSecret = process.env.JWT_SECRET || 'heartable_jwt_secret_key_123';

const createSessionTokens = (user) => ({
  token: jwt.sign({ id: user._id, type: 'access', version: user.tokenVersion }, jwtSecret, { expiresIn: '15m' }),
  refreshToken: jwt.sign({ id: user._id, type: 'refresh', version: user.tokenVersion }, jwtSecret, { expiresIn: '30d' })
});

const getUserResponse = (user) => ({
  _id: user._id,
  fullName: user.fullName,
  email: user.email,
  mobileNumber: user.mobileNumber,
  role: user.role,
  verificationStatus: user.verificationStatus,
  onboardingStep: user.onboardingStep,
  ...createSessionTokens(user)
});

// @desc    Register a new user
// @route   POST /api/auth/register
// @access  Public
exports.register = async (req, res) => {
  try {
    const { fullName, email, mobileNumber, password, role } = req.body;

    // Check if user already exists
    const emailExists = await User.findOne({ email });
    if (emailExists) {
      return res.status(400).json({ success: false, message: 'Email already registered' });
    }

    const mobileExists = await User.findOne({ mobileNumber });
    if (mobileExists) {
      return res.status(400).json({ success: false, message: 'Mobile number already registered' });
    }

    // Create user
    const user = await User.create({
      fullName,
      email,
      mobileNumber,
      password,
      role: role || 'User'
    });

    if (user) {
      // Create default settings
      await PrivacySettings.create({ userId: user._id });
      
      res.status(201).json({
        success: true,
        data: getUserResponse(user)
      });
    } else {
      res.status(400).json({ success: false, message: 'Invalid user data' });
    }
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Authenticate user & get token
// @route   POST /api/auth/login
// @access  Public
exports.login = async (req, res) => {
  try {
    const { loginKey, password } = req.body; // loginKey can be email or mobileNumber

    if (!loginKey || !password) {
      return res.status(400).json({ success: false, message: 'Please provide email/mobile and password' });
    }

    // Check for user
    const user = await User.findOne({
      $or: [{ email: loginKey.toLowerCase() }, { mobileNumber: loginKey }]
    }).select('+password');

    if (!user) {
      return res.status(401).json({ success: false, message: 'Invalid credentials' });
    }

    if (user.accountStatus === 'Blocked') {
      return res.status(403).json({ success: false, message: 'Your account has been blocked. Please contact support.' });
    }

    // Check if password matches
    const isMatch = await user.matchPassword(password);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Invalid credentials' });
    }

    res.status(200).json({
      success: true,
      data: getUserResponse(user)
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Google Sign In / Sign Up
// @route   POST /api/auth/google
// @access  Public
exports.googleLogin = async (req, res) => {
  try {
    const { idToken, email, fullName, mobileNumber } = req.body;

    if (!email) {
      return res.status(400).json({ success: false, message: 'Email is required for Google Sign In' });
    }

    // Verify token here (in production, use google-auth-library)
    // For local/mock verification, find or create the user directly
    let user = await User.findOne({ email: email.toLowerCase() });

    if (!user) {
      // Register new user via Google
      user = await User.create({
        fullName: fullName || 'Google User',
        email: email.toLowerCase(),
        mobileNumber: mobileNumber || `G-${Date.now()}`, // Temporary placeholder mobile number
        password: Math.random().toString(36).slice(-10), // Random temporary password
        verificationStatus: 'Verified' // Automatically verified via Google
      });

      await PrivacySettings.create({ userId: user._id });
    }

    if (user.accountStatus === 'Blocked') {
      return res.status(403).json({ success: false, message: 'Your account has been blocked.' });
    }

    res.status(200).json({
      success: true,
      data: getUserResponse(user)
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Apple Sign In / Sign Up
// @route   POST /api/auth/apple
// @access  Public
exports.appleLogin = async (req, res) => {
  try {
    const { identityToken, email, fullName, mobileNumber } = req.body;

    if (!email) {
      return res.status(400).json({ success: false, message: 'Email is required for Apple Sign In' });
    }

    let user = await User.findOne({ email: email.toLowerCase() });

    if (!user) {
      // Register new user via Apple
      user = await User.create({
        fullName: fullName || 'Apple User',
        email: email.toLowerCase(),
        mobileNumber: mobileNumber || `A-${Date.now()}`, // Temporary placeholder mobile number
        password: Math.random().toString(36).slice(-10),
        verificationStatus: 'Verified'
      });

      await PrivacySettings.create({ userId: user._id });
    }

    if (user.accountStatus === 'Blocked') {
      return res.status(403).json({ success: false, message: 'Your account has been blocked.' });
    }

    res.status(200).json({
      success: true,
      data: getUserResponse(user)
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Exchange a refresh token for a new session token pair
// @route   POST /api/auth/refresh
// @access  Public
exports.refresh = async (req, res) => {
  try {
    const { refreshToken } = req.body;
    if (!refreshToken) {
      return res.status(401).json({ success: false, message: 'Refresh token is required' });
    }

    const decoded = jwt.verify(refreshToken, jwtSecret);
    if (decoded.type !== 'refresh') {
      return res.status(401).json({ success: false, message: 'Invalid refresh token' });
    }

    const user = await User.findById(decoded.id);
    if (!user || user.accountStatus === 'Blocked' || user.tokenVersion !== decoded.version) {
      return res.status(401).json({ success: false, message: 'Refresh session is no longer valid' });
    }

    res.status(200).json({ success: true, data: createSessionTokens(user) });
  } catch (_) {
    res.status(401).json({ success: false, message: 'Refresh token expired or invalid' });
  }
};

// @desc    End all active sessions for the current user
// @route   POST /api/auth/logout
// @access  Private
exports.logout = async (req, res) => {
  try {
    await User.findByIdAndUpdate(req.user.id, { $inc: { tokenVersion: 1 } });
    res.status(200).json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Permanently delete the current user and all related records
// @route   DELETE /api/auth/account
// @access  Private
exports.deleteAccount = async (req, res) => {
  try {
    const userId = req.user.id;
    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    const [profile, conversations] = await Promise.all([
      Profile.findOne({ userId }).select('profilePicture').lean(),
      Conversation.find({ participants: userId }).select('_id').lean()
    ]);
    const conversationIds = conversations.map((conversation) => conversation._id);

    await Promise.all([
      Profile.deleteOne({ userId }),
      DisabilityInfo.deleteOne({ userId }),
      PartnerPreferences.deleteOne({ userId }),
      PrivacySettings.deleteOne({ userId }),
      Proposal.deleteMany({
        $or: [{ senderId: userId }, { receiverId: userId }]
      }),
      Interest.deleteMany({
        $or: [{ senderId: userId }, { receiverId: userId }]
      }),
      Report.deleteMany({
        $or: [{ reportedUserId: userId }, { reportedByUserId: userId }]
      }),
      Notification.deleteMany({ userId }),
      DeviceToken.deleteMany({ userId }),
      Message.deleteMany({ conversationId: { $in: conversationIds } }),
      Conversation.deleteMany({ _id: { $in: conversationIds } })
    ]);

    await User.findByIdAndDelete(userId);

    const profilePicture = profile?.profilePicture;
    if (profilePicture?.startsWith('/uploads/')) {
      const filename = path.basename(profilePicture);
      if (filename !== 'default-avatar.png') {
        const photoPath = path.join(__dirname, '../uploads', filename);
        await fs.promises.unlink(photoPath).catch((error) => {
          if (error.code !== 'ENOENT') {
            console.error('Could not remove deleted profile photo:', error);
          }
        });
      }
    }

    res.status(200).json({
      success: true,
      message: 'Your profile and account have been permanently deleted'
    });
  } catch (error) {
    console.error('Delete account failed:', error);
    res.status(500).json({ success: false, message: 'Could not delete your profile' });
  }
};

const onboardingSteps = ['basic', 'disability', 'preferences', 'photos', 'privacy', 'complete'];

exports.updateOnboardingProgress = async (req, res) => {
  const { onboardingStep } = req.body;
  if (!onboardingSteps.includes(onboardingStep)) {
    return res.status(400).json({ success: false, message: 'Invalid onboarding step' });
  }
  const user = await User.findByIdAndUpdate(
    req.user.id,
    { $set: { onboardingStep } },
    { new: true }
  );
  res.status(200).json({ success: true, data: { onboardingStep: user.onboardingStep } });
};

// @desc    Register the current device for Firebase Cloud Messaging
// @route   POST /api/auth/device-token
// @access  Private
exports.registerDeviceToken = async (req, res) => {
  const { token, platform } = req.body;
  if (!token || !['android', 'ios', 'web'].includes(platform)) {
    return res.status(400).json({ success: false, message: 'A valid device token and platform are required' });
  }
  await DeviceToken.findOneAndUpdate(
    { token },
    { userId: req.user.id, token, platform },
    { upsert: true, new: true, setDefaultsOnInsert: true }
  );
  res.status(200).json({ success: true });
};

// @desc    Remove the current device from Firebase Cloud Messaging
// @route   DELETE /api/auth/device-token
// @access  Private
exports.removeDeviceToken = async (req, res) => {
  if (req.body.token) await DeviceToken.deleteOne({ userId: req.user.id, token: req.body.token });
  res.status(200).json({ success: true });
};

// @desc    Get current user profile details
// @route   GET /api/auth/me
// @access  Private
exports.getMe = async (req, res) => {
  try {
    const [user, profile, disability, preferences, privacy] = await Promise.all([
      User.findById(req.user.id),
      Profile.findOne({ userId: req.user.id }),
      DisabilityInfo.findOne({ userId: req.user.id }),
      PartnerPreferences.findOne({ userId: req.user.id }),
      PrivacySettings.findOne({ userId: req.user.id })
    ]);

    // Migrate accounts created before onboarding progress was persisted.
    if (user && user.$isDefault('onboardingStep')) {
      const inferredStep = !profile
          ? 'basic'
          : !disability
              ? 'disability'
              : !preferences
                  ? 'preferences'
                  : !profile.profilePicture
                      ? 'photos'
                      : 'privacy';
      user.onboardingStep = inferredStep;
      await user.save();
    }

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
