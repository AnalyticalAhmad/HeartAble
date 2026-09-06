const mongoose = require('mongoose');

const DisabilityInfoSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    unique: true
  },
  disabilityCategory: {
    type: [String],
    required: [true, 'Please select at least one category'],
    enum: ['Mobility', 'Hearing', 'Vision', 'Speech', 'Cognitive', 'Chronic condition', 'Dwarfism', 'Other']
  },
  disabilityDescription: {
    type: String,
    required: [true, 'Please add disability description']
  },
  wheelchairUser: {
    type: Boolean,
    default: false
  },
  independentLiving: {
    type: Boolean,
    default: false
  },
  additionalNotes: {
    type: String,
    default: ''
  },
  categoryDetails: {
    type: String,
    default: ''
  },
  otherSupportDetails: {
    type: String,
    default: ''
  }
}, {
  timestamps: true
});

module.exports = mongoose.model('DisabilityInfo', DisabilityInfoSchema);
