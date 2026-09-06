const mongoose = require('mongoose');

const ProfileSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    unique: true
  },
  profilePicture: {
    type: String,
    default: ''
  },
  photoVisibility: {
    type: String,
    enum: ['everyone', 'approval'],
    default: 'everyone'
  },
  dateOfBirth: {
    type: String,
    required: [true, 'Please add date of birth']
  },
  gender: {
    type: String,
    required: [true, 'Please select gender'],
    enum: ['Male', 'Female', 'Other']
  },
  city: {
    type: String,
    required: [true, 'Please add city']
  },
  country: {
    type: String,
    required: [true, 'Please add country']
  },
  religion: {
    type: String,
    required: [true, 'Please add religion']
  },
  sect: {
    type: String,
    default: ''
  },
  maritalStatus: {
    type: String,
    required: [true, 'Please add marital status'],
    enum: ['Single', 'Divorced', 'Widowed', 'Married']
  },
  education: {
    type: String,
    default: ''
  },
  profession: {
    type: String,
    default: ''
  },
  occupation: {
    type: String,
    default: ''
  },
  height: {
    type: String,
    default: ''
  },
  languagesSpoken: {
    type: [String],
    default: []
  },
  aboutMe: {
    type: String,
    default: ''
  },
  myStory: {
    type: String,
    default: ''
  },
  isVerified: {
    type: Boolean,
    default: false
  },
  familyValues: { type: String, default: '' },
  interests: { type: String, default: '' },
  foodPreference: { type: String, default: '' },
  smoking: { type: String, default: '' },
  religiousPreference: { type: String, default: '' },
  personalityTags: { type: [String], default: [] }
}, {
  timestamps: true
});

module.exports = mongoose.model('Profile', ProfileSchema);
