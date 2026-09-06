const mongoose = require('mongoose');
const Profile = require('./models/Profile');
mongoose.connect('mongodb://127.0.0.1:27017/heartable').then(async () => {
  // Find a profile
  let profile = await Profile.findOne();
  console.log("Before:", profile.photoVisibility);
  
  const reqBody = { photoVisibility: 'approval' };
  const { photoVisibility } = reqBody;
  const profileData = {};
  if (photoVisibility !== undefined) profileData.photoVisibility = photoVisibility;
  
  Object.keys(profileData).forEach(key => {
    if (profileData[key] === undefined) {
      delete profileData[key];
    }
  });
  
  profile = await Profile.findOneAndUpdate(
    { _id: profile._id },
    { $set: profileData },
    { new: true, runValidators: true }
  );
  
  console.log("After:", profile.photoVisibility);
  process.exit(0);
});
