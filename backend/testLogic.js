const mongoose = require('mongoose');
const PrivacySettings = require('./models/PrivacySettings');
mongoose.connect('mongodb://127.0.0.1:27017/heartable').then(async () => {
  const targetUserId = '6a3e1d7638e5652c26eb508e'; // Assuming this is Ahmad
  const privacy = await PrivacySettings.findOne({ userId: targetUserId });
  console.log("Privacy:", privacy);
  
  if (privacy) {
    const showEmail = (privacy && privacy.showEmail && !privacy.hideContactDetails);
    const showMobileNumber = (privacy && privacy.showMobileNumber && !privacy.hideContactDetails);
    console.log("showEmail evaluates to:", showEmail);
    console.log("showMobileNumber evaluates to:", showMobileNumber);
  }
  process.exit(0);
});
