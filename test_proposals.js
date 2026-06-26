const mongoose = require('mongoose');
const Proposal = require('./backend/models/Proposal');
const User = require('./backend/models/User');

mongoose.connect('mongodb://localhost:27017/heartable_db', { useNewUrlParser: true, useUnifiedTopology: true })
  .then(async () => {
    const sent = await Proposal.find({}).populate('receiverId', 'fullName email verificationStatus');
    console.log(JSON.stringify(sent, null, 2));
    process.exit(0);
  });
