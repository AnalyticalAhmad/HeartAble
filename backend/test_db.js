const mongoose = require('mongoose');
const User = require('./models/User');

mongoose.connect('mongodb://localhost:27017/heartable').then(async () => {
  const users = await User.find({}, 'fullName _id email');
  console.log("Users:", users);
  process.exit(0);
});
