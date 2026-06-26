const mongoose = require('mongoose');
const assert = require('assert');

// Test Model requires to ensure no syntax/compilation issues
try {
  const User = require('./models/User');
  const Profile = require('./models/Profile');
  const DisabilityInfo = require('./models/DisabilityInfo');
  const PartnerPreferences = require('./models/PartnerPreferences');
  const PrivacySettings = require('./models/PrivacySettings');
  const Proposal = require('./models/Proposal');
  const Interest = require('./models/Interest');
  const Conversation = require('./models/Conversation');
  const Message = require('./models/Message');
  const Notification = require('./models/Notification');
  const Report = require('./models/Report');

  console.log('✅ All Mongoose Models parsed and loaded successfully!');
} catch (error) {
  console.error('❌ Model Loading Failure:', error);
  process.exit(1);
}

// Test MongoDB Connection
const testConnection = async () => {
  try {
    const mongoUri = 'mongodb://127.0.0.1:27017/heartable_test';
    console.log(`Connecting to Test MongoDB: ${mongoUri}...`);
    
    await mongoose.connect(mongoUri);
    console.log('✅ Connected to MongoDB successfully!');
    
    // Clear test db connection
    await mongoose.connection.close();
    console.log('✅ Connection closed cleanly.');
    console.log('\n🎉 ALL BACKEND COMPILING AND DATABASE SANITY TESTS PASSED!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Database Connection Failure:', error.message);
    process.exit(1);
  }
};

testConnection();
