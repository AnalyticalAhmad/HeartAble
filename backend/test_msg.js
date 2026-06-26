const mongoose = require('mongoose');
const Message = require('./models/Message');

mongoose.connect('mongodb://localhost:27017/heartable').then(async () => {
  const msgs = await Message.find({});
  console.log("All Messages:", msgs);
  process.exit(0);
});
