const mongoose = require('mongoose');
mongoose.connect('mongodb://127.0.0.1:27017/heartable').then(async () => {
  const User = mongoose.connection.db.collection('users');
  const Interest = mongoose.connection.db.collection('interests');
  const interests = await Interest.find({}).toArray();
  console.log("All interests:", interests);
  process.exit(0);
});
