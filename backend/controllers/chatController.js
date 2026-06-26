const Conversation = require('../models/Conversation');
const Message = require('../models/Message');
const Profile = require('../models/Profile');
const User = require('../models/User');

// @desc    Get all conversations for user
// @route   GET /api/chat/conversations
// @access  Private
exports.getConversations = async (req, res) => {
  try {
    const conversations = await Conversation.find({
      participants: req.user.id
    })
      .populate('participants', 'fullName verificationStatus')
      .sort('-lastMessageTime');

    const conversationList = [];

    for (const conv of conversations) {
      // Find the other participant
      const otherUser = conv.participants.find(
        (p) => p._id.toString() !== req.user.id.toString()
      );

      if (!otherUser) continue;

      // Fetch other user's profile picture
      const otherProfile = await Profile.findOne({ userId: otherUser._id });

      conversationList.push({
        _id: conv._id,
        lastMessage: conv.lastMessage,
        lastMessageTime: conv.lastMessageTime,
        recipient: {
          _id: otherUser._id,
          fullName: otherUser.fullName,
          verificationStatus: otherUser.verificationStatus,
          profilePicture: otherProfile ? otherProfile.profilePicture : ''
        }
      });
    }

    res.status(200).json({
      success: true,
      data: conversationList
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get message history for conversation
// @route   GET /api/chat/messages/:convId
// @access  Private
exports.getMessages = async (req, res) => {
  try {
    const { convId } = req.params;

    // Check if conversation exists and user is a participant
    const conversation = await Conversation.findById(convId);
    if (!conversation) {
      return res.status(404).json({ success: false, message: 'Conversation not found' });
    }

    if (!conversation.participants.map(p => p.toString()).includes(req.user.id.toString())) {
      return res.status(401).json({ success: false, message: 'Not authorized to access these messages' });
    }

    const messages = await Message.find({ conversationId: convId })
      .sort('createdDate')
      .limit(100); // Pagination/limit for optimization

    res.status(200).json({
      success: true,
      data: messages
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};
