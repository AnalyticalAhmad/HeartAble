const mongoose = require('mongoose');

const PartnerPreferencesSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    unique: true
  },
  preferredAgeRange: {
    min: {
      type: Number,
      default: 18
    },
    max: {
      type: Number,
      default: 70
    }
  },
  preferredCountry: {
    type: String,
    default: 'Any'
  },
  preferredCity: {
    type: String,
    default: 'Any'
  },
  religionPreference: {
    type: String,
    default: 'Any'
  },
  maritalStatusPreference: {
    type: String,
    default: 'Any'
  },
  disabilityPreference: {
    type: [String],
    default: []
  },
  educationPreference: {
    type: String,
    default: 'Any'
  },
  importantQualities: {
    type: String,
    default: ''
  }
}, {
  timestamps: true
});

module.exports = mongoose.model('PartnerPreferences', PartnerPreferencesSchema);
