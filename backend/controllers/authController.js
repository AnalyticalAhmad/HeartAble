const User = require('../models/User');
const Profile = require('../models/Profile');
const PrivacySettings = require('../models/PrivacySettings');
const DisabilityInfo = require('../models/DisabilityInfo');
const PartnerPreferences = require('../models/PartnerPreferences');
const jwt = require('jsonwebtoken');

// Helper function to generate JWT
const generateToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET || 'heartable_jwt_secret_key_123', {
    expiresIn: '30d'
  });
};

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
        data: {
          _id: user._id,
          fullName: user.fullName,
          email: user.email,
          mobileNumber: user.mobileNumber,
          role: user.role,
          token: generateToken(user._id)
        }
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
      data: {
        _id: user._id,
        fullName: user.fullName,
        email: user.email,
        mobileNumber: user.mobileNumber,
        role: user.role,
        verificationStatus: user.verificationStatus,
        token: generateToken(user._id)
      }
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
      data: {
        _id: user._id,
        fullName: user.fullName,
        email: user.email,
        mobileNumber: user.mobileNumber,
        role: user.role,
        verificationStatus: user.verificationStatus,
        token: generateToken(user._id)
      }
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
      data: {
        _id: user._id,
        fullName: user.fullName,
        email: user.email,
        mobileNumber: user.mobileNumber,
        role: user.role,
        verificationStatus: user.verificationStatus,
        token: generateToken(user._id)
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get current user profile details
// @route   GET /api/auth/me
// @access  Private
exports.getMe = async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    const profile = await Profile.findOne({ userId: req.user.id });
    const disability = await DisabilityInfo.findOne({ userId: req.user.id });
    const preferences = await PartnerPreferences.findOne({ userId: req.user.id });
    const privacy = await PrivacySettings.findOne({ userId: req.user.id });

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
