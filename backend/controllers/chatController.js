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

      // Fetch unread messages count sent by the other user
      const unreadCount = await Message.countDocuments({
        conversationId: conv._id,
        senderId: otherUser._id,
        readStatus: false
      });
      const latestMessage = conv.lastMessageSenderId
        ? null
        : await Message.findOne({ conversationId: conv._id })
          .sort('-createdDate')
          .select('senderId')
          .lean();

      conversationList.push({
        _id: conv._id,
        lastMessage: conv.lastMessage,
        lastMessageTime: conv.lastMessageTime,
        lastMessageSenderId:
          conv.lastMessageSenderId?.toString() ||
          latestMessage?.senderId?.toString() ||
          '',
        unreadCount: unreadCount,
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

// @desc    Mark all messages in a conversation as read
// @route   PUT /api/chat/:convId/read
// @access  Private
exports.markMessagesRead = async (req, res) => {
  try {
    const { convId } = req.params;

    // Check if conversation exists and user is a participant
    const conversation = await Conversation.findById(convId);
    if (!conversation) {
      return res.status(404).json({ success: false, message: 'Conversation not found' });
    }

    if (!conversation.participants.map(p => p.toString()).includes(req.user.id.toString())) {
      return res.status(401).json({ success: false, message: 'Not authorized' });
    }

    // Update all unread messages in this conversation where sender is NOT the current user
    await Message.updateMany(
      { 
        conversationId: convId, 
        senderId: { $ne: req.user.id },
        readStatus: false 
      },
      { 
        $set: { readStatus: true } 
      }
    );

    // Emit socket event to notify the sender that their messages were read
    if (req.io) {
      req.io.to(convId).emit('messagesRead', { 
        conversationId: convId, 
        readerId: req.user.id 
      });
    }

    res.status(200).json({ success: true, message: 'Messages marked as read' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};
