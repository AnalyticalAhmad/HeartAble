const mongoose = require('mongoose');
const Profile = require('./backend/models/Profile');
require('dotenv').config({ path: './backend/.env' });

async function run() {
  await mongoose.connect(process.env.MONGO_URI);
  const profile = await Profile.findOne();
  if (!profile) {
    console.log("No profile found");
    process.exit();
  }
  console.log("Profile before:", profile.profession, profile.height);
  
  const profileData = {
    profession: 'Test Engineer',
    height: '6 ft',
    age: undefined,
    gender: undefined
  };
  
  const updated = await Profile.findOneAndUpdate(
    { _id: profile._id },
    { $set: profileData },
    { new: true, runValidators: true }
  );
  
  console.log("Profile after:", updated.profession, updated.height);
  process.exit();
}
run();
