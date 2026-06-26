const mongoose = require('mongoose');

const PrivacySettingsSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    unique: true
  },
  showEmail: {
    type: Boolean,
    default: false
  },
  showMobileNumber: {
    type: Boolean,
    default: false
  },
  hideContactDetails: {
    type: Boolean,
    default: true
  }
}, {
  timestamps: true
});

module.exports = mongoose.model('PrivacySettings', PrivacySettingsSchema);
