const Profile = require('../models/Profile');
const DisabilityInfo = require('../models/DisabilityInfo');
const PartnerPreferences = require('../models/PartnerPreferences');
const PrivacySettings = require('../models/PrivacySettings');
const User = require('../models/User');
const Interest = require('../models/Interest');
const Proposal = require('../models/Proposal');
const path = require('path');

// @desc    Setup/Update demographic profile (Step 1 & 5)
// @route   POST /api/profiles/setup
// @access  Private
exports.setupProfile = async (req, res) => {
  try {
    const {
      dateOfBirth,
      gender,
      city,
      country,
      religion,
      sect,
      maritalStatus,
      education,
      profession,
      occupation,
      height,
      languagesSpoken,
      aboutMe,
      myStory,
      familyValues,
      interests,
      foodPreference,
      smoking,
      religiousPreference
    } = req.body;

    let profile = await Profile.findOne({ userId: req.user.id });

    const profileData = {
      userId: req.user.id,
      dateOfBirth,
      gender,
      city,
      country,
      religion,
      sect,
      maritalStatus,
      education,
      profession,
      occupation,
      height,
      languagesSpoken,
      aboutMe,
      myStory,
      familyValues,
      interests,
      foodPreference,
      smoking,
      religiousPreference
    };

    if (profile) {
      profile = await Profile.findOneAndUpdate(
        { userId: req.user.id },
        { $set: profileData },
        { new: true, runValidators: true }
      );
    } else {
      profile = await Profile.create(profileData);
    }

    res.status(200).json({
      success: true,
      data: profile
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Setup/Update Disability info (Step 4)
// @route   POST /api/profiles/disability
// @access  Private
exports.setupDisability = async (req, res) => {
  try {
    const { disabilityCategory, disabilityDescription, wheelchairUser, independentLiving, additionalNotes } = req.body;

    let disability = await DisabilityInfo.findOne({ userId: req.user.id });

    const disabilityData = {
      userId: req.user.id,
      disabilityCategory,
      disabilityDescription,
      wheelchairUser: wheelchairUser === true || wheelchairUser === 'true',
      independentLiving: independentLiving === true || independentLiving === 'true',
      additionalNotes
    };

    if (disability) {
      disability = await DisabilityInfo.findOneAndUpdate(
        { userId: req.user.id },
        { $set: disabilityData },
        { new: true, runValidators: true }
      );
    } else {
      disability = await DisabilityInfo.create(disabilityData);
    }

    res.status(200).json({
      success: true,
      data: disability
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Setup/Update Partner Preferences (Step 6)
// @route   POST /api/profiles/preferences
// @access  Private
exports.setupPreferences = async (req, res) => {
  try {
    const { preferredAgeRange, preferredCountry, preferredCity, religionPreference, maritalStatusPreference, disabilityPreference, educationPreference, importantQualities } = req.body;

    let preferences = await PartnerPreferences.findOne({ userId: req.user.id });

    const preferencesData = {
      userId: req.user.id,
      preferredAgeRange,
      preferredCountry,
      preferredCity,
      religionPreference,
      maritalStatusPreference,
      disabilityPreference,
      educationPreference,
      importantQualities
    };

    if (preferences) {
      preferences = await PartnerPreferences.findOneAndUpdate(
        { userId: req.user.id },
        { $set: preferencesData },
        { new: true }
      );
    } else {
      preferences = await PartnerPreferences.create(preferencesData);
    }

    res.status(200).json({
      success: true,
      data: preferences
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Setup/Update Privacy Settings (Step 7)
// @route   POST /api/profiles/privacy
// @access  Private
exports.setupPrivacy = async (req, res) => {
  try {
    const { showEmail, showMobileNumber, hideContactDetails } = req.body;

    let privacy = await PrivacySettings.findOne({ userId: req.user.id });

    const privacyData = {
      userId: req.user.id,
      showEmail: showEmail === true || showEmail === 'true',
      showMobileNumber: showMobileNumber === true || showMobileNumber === 'true',
      hideContactDetails: hideContactDetails === true || hideContactDetails === 'true'
    };

    if (privacy) {
      privacy = await PrivacySettings.findOneAndUpdate(
        { userId: req.user.id },
        { $set: privacyData },
        { new: true }
      );
    } else {
      privacy = await PrivacySettings.create(privacyData);
    }

    res.status(200).json({
      success: true,
      data: privacy
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Upload profile photo
// @route   POST /api/profiles/photo
// @access  Private
exports.uploadPhoto = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'Please upload an image file' });
    }

    const photoUrl = `/uploads/${req.file.filename}`;

    let profile = await Profile.findOne({ userId: req.user.id });
    if (!profile) {
      // Create profile with default values if it doesn't exist
      profile = await Profile.create({
        userId: req.user.id,
        profilePicture: photoUrl,
        dateOfBirth: '2000-01-01',
        gender: 'Other',
        city: 'Unknown',
        country: 'Unknown',
        religion: 'Unknown',
        maritalStatus: 'Single',
        education: 'Unknown',
        profession: 'Unknown',
        occupation: 'Unknown',
        height: 'Unknown'
      });
    } else {
      profile.profilePicture = photoUrl;
      await profile.save();
    }

    res.status(200).json({
      success: true,
      data: {
        profilePicture: photoUrl
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get suggested match profiles (Matching engine)
// @route   GET /api/profiles/suggested
// @access  Private
exports.getSuggestedProfiles = async (req, res) => {
  try {
    // 1. Get current user profile details
    const myUser = await User.findById(req.user.id);
    const myProfile = await Profile.findOne({ userId: req.user.id });
    
    if (!myProfile) {
      return res.status(400).json({ success: false, message: 'Please complete your profile details first' });
    }

    const myDisability = await DisabilityInfo.findOne({ userId: req.user.id });
    const myPreferences = await PartnerPreferences.findOne({ userId: req.user.id });

    // 2. Fetch all other users with active, verified profiles
    const otherProfiles = await Profile.find({ 
      userId: { $ne: req.user.id },
      isVerified: true 
    }).populate('userId');
    
    // Get list of users we've already liked or sent proposals to, to exclude or show status
    const expressInterests = await Interest.find({ senderId: req.user.id });
    const likedUserIds = expressInterests.map(interest => interest.receiverId.toString());

    const sentProposals = await Proposal.find({ senderId: req.user.id });
    const proposedUserIds = sentProposals.map(prop => prop.receiverId.toString());

    // 3. Compute match percentage & filter profiles
    const suggestions = [];

    for (const profile of otherProfiles) {
      // Basic safety: skip users who don't have basic accounts or are the current user
      if (!profile.userId || profile.userId.accountStatus === 'Blocked') continue;
      if (profile.userId._id.toString() === req.user.id.toString()) continue;

      // Filter by basic gender search logic:
      // If user is Male -> show Female, if Female -> show Male. If preferences are set, use those.
      const oppositeGender = myProfile.gender === 'Male' ? 'Female' : myProfile.gender === 'Female' ? 'Male' : 'Other';
      if (profile.gender !== oppositeGender) {
        // Skip for simple matching, or keep but adjust score. For dating apps, filtering gender is typical.
        // We'll skip if genders match (assuming hetero defaults unless preferences differ)
        // For flexibility, we will check if they have a gender preference (can expand in the future)
      }

      // Fetch other user's disability/privacy details
      const otherDisability = await DisabilityInfo.findOne({ userId: profile.userId._id });
      const otherPrivacy = await PrivacySettings.findOne({ userId: profile.userId._id });

      // Match Compatibility Score Calculator
      let score = 50; // Base score

      // Age preference matching
      if (myPreferences && myPreferences.preferredAgeRange) {
        const minAge = myPreferences.preferredAgeRange.min || 18;
        const maxAge = myPreferences.preferredAgeRange.max || 70;
        
        // Calculate age from dateOfBirth
        let profileAge = 25; // Default fallback
        if (profile.dateOfBirth) {
          const dob = new Date(profile.dateOfBirth);
          const ageDifMs = Date.now() - dob.getTime();
          const ageDate = new Date(ageDifMs);
          profileAge = Math.abs(ageDate.getUTCFullYear() - 1970);
        }

        if (profileAge >= minAge && profileAge <= maxAge) {
          score += 15;
        } else {
          score -= 10;
        }
      }

      // Religion matching
      if (myPreferences && myPreferences.religionPreference && myPreferences.religionPreference !== 'Any') {
        if (profile.religion.toLowerCase() === myPreferences.religionPreference.toLowerCase()) {
          score += 15;
        }
      } else if (profile.religion === myProfile.religion) {
        score += 10; // Soft boost for same religion
      }

      // City/Country matching
      if (myPreferences && myPreferences.preferredCountry && myPreferences.preferredCountry !== 'Any') {
        if (profile.country.toLowerCase() === myPreferences.preferredCountry.toLowerCase()) {
          score += 10;
          if (myPreferences.preferredCity && myPreferences.preferredCity !== 'Any') {
            if (profile.city.toLowerCase() === myPreferences.preferredCity.toLowerCase()) {
              score += 10;
            }
          }
        }
      } else if (profile.country === myProfile.country) {
        score += 8;
        if (profile.city === myProfile.city) {
          score += 8;
        }
      }

      // Disability Acceptance Matching (Crucial for HeartAble)
      if (myPreferences && myPreferences.disabilityPreference && myPreferences.disabilityPreference.length > 0 && otherDisability) {
        // Check if any of other user's disability categories match my preferred types
        const hasMatchingCategory = otherDisability.disabilityCategory.some(cat => 
          myPreferences.disabilityPreference.includes(cat)
        );
        if (hasMatchingCategory) {
          score += 20;
        }
      } else {
        score += 10; // Neutral fallback
      }

      // Education Matching
      if (myPreferences && myPreferences.educationPreference && myPreferences.educationPreference !== 'Any') {
        if (profile.education.toLowerCase().includes(myPreferences.educationPreference.toLowerCase())) {
          score += 10;
        }
      }

      // Normalize score between 60% and 98% for realistic dating feel
      const matchPercentage = Math.min(98, Math.max(60, score));

      // Check if they liked us
      const hasLikedMeInterest = await Interest.findOne({ senderId: profile.userId._id, receiverId: req.user.id });
      // Check if they proposed to us
      const hasProposedToMeProposal = await Proposal.findOne({ senderId: profile.userId._id, receiverId: req.user.id });

      // Check if they are matched
      const isMatched = await Proposal.exists({
        $or: [
          { senderId: req.user.id, receiverId: profile.userId._id, status: 'Accepted' },
          { senderId: profile.userId._id, receiverId: req.user.id, status: 'Accepted' }
        ]
      });

      let conversationId = null;
      if (isMatched) {
        const Conversation = require('../models/Conversation');
        const conv = await Conversation.findOne({
          participants: { $all: [req.user.id, profile.userId._id] }
        });
        if (conv) conversationId = conv._id;
      }

      suggestions.push({
        profile: {
          _id: profile._id,
          userId: {
            _id: profile.userId._id,
            fullName: profile.userId.fullName,
            verificationStatus: profile.userId.verificationStatus
          },
          profilePicture: profile.profilePicture,
          dateOfBirth: profile.dateOfBirth,
          gender: profile.gender,
          city: profile.city,
          country: profile.country,
          religion: profile.religion,
          education: profile.education,
          profession: profile.profession,
          aboutMe: profile.aboutMe
        },
        disability: otherDisability,
        matchPercentage: Math.min(score, 100),
        isLiked: likedUserIds.includes(profile.userId._id.toString()),
        hasLikedMe: !!hasLikedMeInterest,
        requestToMeId: hasLikedMeInterest ? hasLikedMeInterest._id : null,
        isProposed: proposedUserIds.includes(profile.userId._id.toString()),
        hasProposedToMe: !!hasProposedToMeProposal,
        proposalToMeId: hasProposedToMeProposal ? hasProposedToMeProposal._id : null,
        isMatched: !!isMatched,
        conversationId: conversationId
      });
    }

    // Sort by match percentage descending
    suggestions.sort((a, b) => b.matchPercentage - a.matchPercentage);

    res.status(200).json({
      success: true,
      count: suggestions.length,
      data: suggestions
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get profile details by user ID
// @route   GET /api/profiles/user/:userId
// @access  Private
exports.getProfileByUserId = async (req, res) => {
  try {
    const targetUserId = req.params.userId;

    const user = await User.findById(targetUserId);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    const profile = await Profile.findOne({ userId: targetUserId });
    const disability = await DisabilityInfo.findOne({ userId: targetUserId });
    const preferences = await PartnerPreferences.findOne({ userId: targetUserId });
    const privacy = await PrivacySettings.findOne({ userId: targetUserId });

    // Check if we liked them
    const isLiked = await Interest.exists({ senderId: req.user.id, receiverId: targetUserId });
    // Check if they liked us (sent a request)
    const hasLikedMeInterest = await Interest.findOne({ senderId: targetUserId, receiverId: req.user.id });

    // Check if we proposed to them
    const isProposed = await Proposal.exists({ senderId: req.user.id, receiverId: targetUserId });
    // Check if they proposed to us
    const hasProposedToMeProposal = await Proposal.findOne({ senderId: targetUserId, receiverId: req.user.id });

    // Check if they are matched (Accepted proposal in either direction)
    const isMatched = await Proposal.exists({
      $or: [
        { senderId: req.user.id, receiverId: targetUserId, status: 'Accepted' },
        { senderId: targetUserId, receiverId: req.user.id, status: 'Accepted' }
      ]
    });

    let conversationId = null;
    if (isMatched) {
      const Conversation = require('../models/Conversation');
      const conv = await Conversation.findOne({
        participants: { $all: [req.user.id, targetUserId] }
      });
      if (conv) conversationId = conv._id;
    }

    res.status(200).json({
      success: true,
      data: {
        user: {
          _id: user._id,
          fullName: user.fullName,
          email: privacy && privacy.showEmail ? user.email : (privacy && privacy.hideContactDetails ? 'Hidden' : user.email),
          mobileNumber: privacy && privacy.showMobileNumber ? user.mobileNumber : (privacy && privacy.hideContactDetails ? 'Hidden' : user.mobileNumber),
          verificationStatus: user.verificationStatus
        },
        profile,
        disability,
        preferences,
        privacy,
        isLiked: !!isLiked,
        hasLikedMe: !!hasLikedMeInterest,
        requestToMeId: hasLikedMeInterest ? hasLikedMeInterest._id : null,
        isProposed: !!isProposed,
        hasProposedToMe: !!hasProposedToMeProposal,
        proposalToMeId: hasProposedToMeProposal ? hasProposedToMeProposal._id : null,
        isMatched: !!isMatched,
        conversationId: conversationId
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Express interest (Like a profile)
// @route   POST /api/profiles/interest
// @access  Private
exports.expressInterest = async (req, res) => {
  try {
    const { receiverId } = req.body;

    if (!receiverId) {
      return res.status(400).json({ success: false, message: 'Receiver ID is required' });
    }

    // Check if already liked
    const existing = await Interest.findOne({ senderId: req.user.id, receiverId });
    if (existing) {
      return res.status(400).json({ success: false, message: 'Interest already expressed' });
    }

    await Interest.create({
      senderId: req.user.id,
      receiverId
    });

    res.status(200).json({
      success: true,
      message: 'Interest expressed successfully'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Cancel/Withdraw interest request
// @route   DELETE /api/profiles/interest/:receiverId
// @access  Private
exports.cancelInterest = async (req, res) => {
  try {
    const { receiverId } = req.params;

    if (!receiverId) {
      return res.status(400).json({ success: false, message: 'Receiver ID is required' });
    }

    const deleted = await Interest.findOneAndDelete({ senderId: req.user.id, receiverId });
    if (!deleted) {
      return res.status(404).json({ success: false, message: 'No interest request found to cancel' });
    }

    res.status(200).json({
      success: true,
      message: 'Interest request cancelled successfully'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};
