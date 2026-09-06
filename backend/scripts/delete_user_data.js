require('dotenv').config();

const mongoose = require('mongoose');
const Conversation = require('../models/Conversation');
const DeviceToken = require('../models/DeviceToken');
const DisabilityInfo = require('../models/DisabilityInfo');
const Interest = require('../models/Interest');
const Message = require('../models/Message');
const Notification = require('../models/Notification');
const PartnerPreferences = require('../models/PartnerPreferences');
const PrivacySettings = require('../models/PrivacySettings');
const Profile = require('../models/Profile');
const Proposal = require('../models/Proposal');
const Report = require('../models/Report');
const User = require('../models/User');

const emails = ['itzahmad687@gmail.com', 'eman@gmail.com'];
const confirmed = process.argv.includes('--confirm');

async function countForUsers(userIds) {
  const userFilter = { $in: userIds };
  const conversations = await Conversation.find({ participants: userFilter }).select('_id').lean();
  const conversationIds = conversations.map((conversation) => conversation._id);

  return {
    users: await User.countDocuments({ _id: userFilter }),
    profiles: await Profile.countDocuments({ userId: userFilter }),
    disabilityInfo: await DisabilityInfo.countDocuments({ userId: userFilter }),
    deviceTokens: await DeviceToken.countDocuments({ userId: userFilter }),
    partnerPreferences: await PartnerPreferences.countDocuments({ userId: userFilter }),
    privacySettings: await PrivacySettings.countDocuments({ userId: userFilter }),
    notifications: await Notification.countDocuments({ userId: userFilter }),
    proposals: await Proposal.countDocuments({ $or: [{ senderId: userFilter }, { receiverId: userFilter }] }),
    interests: await Interest.countDocuments({ $or: [{ senderId: userFilter }, { receiverId: userFilter }] }),
    reports: await Report.countDocuments({ $or: [{ reportedUserId: userFilter }, { reportedByUserId: userFilter }] }),
    conversations: conversationIds.length,
    messages: await Message.countDocuments({ $or: [{ conversationId: { $in: conversationIds } }, { senderId: userFilter }] })
  };
}

async function deleteUserData(userIds) {
  const userFilter = { $in: userIds };
  const conversations = await Conversation.find({ participants: userFilter }).select('_id').lean();
  const conversationIds = conversations.map((conversation) => conversation._id);

  const results = await Promise.all([
    Message.deleteMany({ $or: [{ conversationId: { $in: conversationIds } }, { senderId: userFilter }] }),
    Conversation.deleteMany({ _id: { $in: conversationIds } }),
    DisabilityInfo.deleteMany({ userId: userFilter }),
    DeviceToken.deleteMany({ userId: userFilter }),
    Interest.deleteMany({ $or: [{ senderId: userFilter }, { receiverId: userFilter }] }),
    Notification.deleteMany({ userId: userFilter }),
    PartnerPreferences.deleteMany({ userId: userFilter }),
    PrivacySettings.deleteMany({ userId: userFilter }),
    Profile.deleteMany({ userId: userFilter }),
    Proposal.deleteMany({ $or: [{ senderId: userFilter }, { receiverId: userFilter }] }),
    Report.deleteMany({ $or: [{ reportedUserId: userFilter }, { reportedByUserId: userFilter }] })
  ]);

  const users = await User.deleteMany({ _id: userFilter });
  return { relatedDocuments: results.reduce((total, result) => total + result.deletedCount, 0), users: users.deletedCount };
}

async function main() {
  await mongoose.connect(process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/heartable');
  const users = await User.find({ email: { $in: emails } }).select('_id email').lean();
  const foundEmails = new Set(users.map((user) => user.email));
  const missingEmails = emails.filter((email) => !foundEmails.has(email));

  console.log(JSON.stringify({ foundEmails: [...foundEmails], missingEmails, records: await countForUsers(users.map((user) => user._id)) }, null, 2));
  if (!confirmed) {
    console.log('Dry run only. Re-run with --confirm to permanently delete these records.');
    return;
  }

  console.log(JSON.stringify({ deleted: await deleteUserData(users.map((user) => user._id)) }, null, 2));
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => mongoose.disconnect());
