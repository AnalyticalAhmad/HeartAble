const Proposal = require('../models/Proposal');
const User = require('../models/User');
const Notification = require('../models/Notification');
const Conversation = require('../models/Conversation');
const Interest = require('../models/Interest');
const Profile = require('../models/Profile');
const nodemailer = require('nodemailer');
const { sendPush } = require('../utils/pushNotifications');

// Setup Nodemailer Transporter
const createTransporter = async () => {
  // Use environment variables if available
  if (process.env.SMTP_HOST && process.env.SMTP_USER) {
    return nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port: parseInt(process.env.SMTP_PORT || '587'),
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASS
      }
    });
  }

  // Fallback to Ethereal Mail for local testing
  try {
    const testAccount = await nodemailer.createTestAccount();
    return nodemailer.createTransport({
      host: 'smtp.ethereal.email',
      port: 587,
      secure: false,
      auth: {
        user: testAccount.user,
        pass: testAccount.pass
      }
    });
  } catch (error) {
    console.warn('Nodemailer test account failed. Emails will log to console only.');
    return null;
  }
};

// @desc    Send a matrimonial proposal
// @route   POST /api/proposals/send
// @access  Private
exports.sendProposal = async (req, res) => {
  try {
    const { receiverId, proposalMessage } = req.body;

    if (!receiverId || !proposalMessage) {
      return res.status(400).json({ success: false, message: 'Receiver ID and message are required' });
    }

    // Check if receiver exists
    const receiverUser = await User.findById(receiverId);
    if (!receiverUser) {
      return res.status(404).json({ success: false, message: 'Receiver user not found' });
    }

    // Check if proposal already exists
    const existing = await Proposal.findOne({
      senderId: req.user.id,
      receiverId
    });
    if (existing) {
      return res.status(400).json({ success: false, message: 'Proposal already sent to this user' });
    }

    // Create proposal
    const proposal = await Proposal.create({
      senderId: req.user.id,
      receiverId,
      proposalMessage
    });

    // Create Notification in DB for receiver
    await Notification.create({
      userId: receiverId,
      title: 'New Matrimonial Proposal ❤️',
      message: `${req.user.fullName} has sent you a proposal: "${proposalMessage.substring(0, 40)}..."`
    });
    const senderProfile = await Profile.findOne({ userId: req.user.id })
      .select('profilePicture')
      .lean();
    sendPush(receiverId, {
      title: 'New Matrimonial Proposal ❤️',
      body: `${req.user.fullName} sent you a proposal.`,
      type: 'proposal',
      data: {
        proposalId: proposal._id,
        senderId: req.user.id,
        senderName: req.user.fullName,
        senderPhoto: senderProfile?.profilePicture || ''
      }
    }).catch((error) => console.error('Proposal push failed:', error.message));

    // Send Email to receiver
    const transporter = await createTransporter();
    if (transporter) {
      const mailOptions = {
        from: '"HeartAble ❤️" <no-reply@heartable.app>',
        to: receiverUser.email,
        subject: 'You have received a new matchmaking proposal on HeartAble ❤️',
        text: `Hello ${receiverUser.fullName},\n\nYou have received a new matrimonial proposal from ${req.user.fullName}.\n\nMessage:\n"${proposalMessage}"\n\nLog in to the HeartAble app to view and respond.\n\nWarm regards,\nThe HeartAble Team`,
        html: `
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 20px; border: 1px solid #eee; border-radius: 10px;">
            <h2 style="color: #E91E63; text-align: center;">HeartAble ❤️</h2>
            <p>Hello <strong>${receiverUser.fullName}</strong>,</p>
            <p>You have received a new matchmaking proposal from <strong>${req.user.fullName}</strong>.</p>
            <blockquote style="background: #f9f9f9; border-left: 5px solid #E91E63; padding: 15px; margin: 20px 0; font-style: italic;">
              "${proposalMessage}"
            </blockquote>
            <p style="text-align: center; margin-top: 30px;">
              <a href="#" style="background: linear-gradient(135deg, #FF8A80 0%, #E91E63 100%); color: white; padding: 12px 25px; text-decoration: none; border-radius: 25px; font-weight: bold;">Respond in HeartAble</a>
            </p>
            <hr style="border: 0; border-top: 1px solid #eee; margin-top: 40px;" />
            <p style="font-size: 12px; color: #777; text-align: center;">Where ability meets love.</p>
          </div>
        `
      };

      transporter.sendMail(mailOptions, (err, info) => {
        if (err) {
          console.error('Email sending failed:', err);
        } else {
          console.log('Email sent successfully:', nodemailer.getTestMessageUrl(info) || info.messageId);
        }
      });
    } else {
      console.log(`[Mock Email] To: ${receiverUser.email} - Subject: New Proposal - Content: ${proposalMessage}`);
    }

    if (req.io) {
      req.io.to(receiverId.toString()).emit('newProposalReceived', proposal);
    }

    res.status(201).json({
      success: true,
      data: proposal
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get sent and received proposals + interest requests
// @route   GET /api/proposals/inbox
// @access  Private
exports.getProposals = async (req, res) => {
  try {
    const Profile = require('../models/Profile');
    const Interest = require('../models/Interest');

    // Received proposals
    const received = await Proposal.find({ receiverId: req.user.id })
      .populate('senderId', 'fullName email verificationStatus')
      .sort('-createdDate');

    // Sent proposals
    const sent = await Proposal.find({ senderId: req.user.id })
      .populate('receiverId', 'fullName email verificationStatus')
      .sort('-createdDate');

    // Sent interest requests (to also show in the "Sent" tab)
    const sentInterests = await Interest.find({ senderId: req.user.id })
      .populate('receiverId', 'fullName email verificationStatus')
      .sort('-createdDate');

    // Received interest requests (to show in the "Received" tab)
    const receivedInterests = await Interest.find({ receiverId: req.user.id })
      .populate('senderId', 'fullName email verificationStatus')
      .sort('-createdDate');

    // For received proposals, populate the sender's profile picture
    const receivedList = [];
    for (const prop of received) {
      if (!prop.senderId) continue;
      const profile = await Profile.findOne({ userId: prop.senderId._id });
      let conversationId = null;
      if (prop.status === 'Accepted') {
        const Conversation = require('../models/Conversation');
        const conv = await Conversation.findOne({
          participants: { $all: [req.user.id, prop.senderId._id] }
        });
        if (conv) conversationId = conv._id;
      }
      receivedList.push({
        proposal: prop,
        profilePicture: profile ? profile.profilePicture : '',
        conversationId
      });
    }

    // For received interests, normalize to look like proposals
    for (const interest of receivedInterests) {
      if (!interest.senderId) continue;
      // Skip if there's already a proposal from the same sender
      const alreadyHasProposal = received.some(p => p.senderId && p.senderId._id.toString() === interest.senderId._id.toString());
      if (alreadyHasProposal) continue;

      const profile = await Profile.findOne({ userId: interest.senderId._id });
      receivedList.push({
        proposal: {
          _id: interest._id,
          senderId: interest.senderId,
          receiverId: interest.receiverId,
          proposalMessage: 'Sent you a request ❤️',
          status: 'Request',
          createdDate: interest.createdDate || interest.createdAt,
        },
        profilePicture: profile ? profile.profilePicture : ''
      });
    }

    // For sent proposals, populate the receiver's profile picture
    const sentList = [];
    for (const prop of sent) {
      if (!prop.receiverId) continue;
      const profile = await Profile.findOne({ userId: prop.receiverId._id });
      let conversationId = null;
      if (prop.status === 'Accepted') {
        const Conversation = require('../models/Conversation');
        const conv = await Conversation.findOne({
          participants: { $all: [req.user.id, prop.receiverId._id] }
        });
        if (conv) conversationId = conv._id;
      }
      sentList.push({
        proposal: prop,
        profilePicture: profile ? profile.profilePicture : '',
        conversationId
      });
    }

    // For sent interests, normalize to look like proposals
    for (const interest of sentInterests) {
      if (!interest.receiverId) continue;
      // Skip if there's already a proposal to the same receiver
      const alreadyHasProposal = sent.some(p => p.receiverId && p.receiverId._id.toString() === interest.receiverId._id.toString());
      if (alreadyHasProposal) continue;

      const profile = await Profile.findOne({ userId: interest.receiverId._id });
      sentList.push({
        proposal: {
          _id: interest._id,
          senderId: interest.senderId,
          receiverId: interest.receiverId,
          proposalMessage: 'Sent a request ❤️',
          status: 'Request',
          createdDate: interest.createdDate || interest.createdAt,
        },
        profilePicture: profile ? profile.profilePicture : ''
      });
    }

    // Sort combined lists by date
    receivedList.sort((a, b) => new Date(b.proposal.createdDate) - new Date(a.proposal.createdDate));
    sentList.sort((a, b) => new Date(b.proposal.createdDate) - new Date(a.proposal.createdDate));

    console.log(`[getProposals] userId: ${req.user.id}`);
    console.log(`[getProposals] received proposals: ${received.length}, received interests: ${receivedInterests.length}`);
    console.log(`[getProposals] sent proposals: ${sent.length}, sent interests: ${sentInterests.length}`);

    res.status(200).json({
      success: true,
      data: {
        received: receivedList,
        sent: sentList
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Respond to proposal (Accept/Reject)
// @route   PUT /api/proposals/respond
// @access  Private
exports.respondToProposal = async (req, res) => {
  try {
    const { proposalId, status } = req.body; // status: 'Accepted' or 'Rejected'

    if (!proposalId || !['Accepted', 'Rejected'].includes(status)) {
      return res.status(400).json({ success: false, message: 'Proposal ID and a valid status (Accepted/Rejected) are required' });
    }

    let proposal = await Proposal.findById(proposalId);
    let isInterest = false;

    if (!proposal) {
      // Try finding it in Interests
      const interest = await Interest.findById(proposalId);
      if (!interest) {
        return res.status(404).json({ success: false, message: 'Proposal/Request not found' });
      }
      isInterest = true;
      
      // If found in Interests, convert to a Proposal when Accepted
      if (status === 'Accepted') {
        proposal = await Proposal.create({
          senderId: interest.senderId,
          receiverId: interest.receiverId,
          proposalMessage: 'Sent a request ❤️',
          status: 'Accepted'
        });
        await Interest.findByIdAndDelete(proposalId);
      } else {
        // If rejected, just delete the interest
        await Interest.findByIdAndDelete(proposalId);
        await Notification.create({
          userId: interest.senderId,
          title: 'Request Rejected',
          message: `${req.user.fullName} has declined your connection request.`
        });
        sendPush(interest.senderId, {
          title: 'Request Rejected',
          body: `${req.user.fullName} has declined your connection request.`,
          type: 'interest_response',
          data: { interestId: interest._id, status }
        }).catch((error) => console.error('Interest response push failed:', error.message));
        return res.status(200).json({ success: true, message: 'Request rejected' });
      }
    }

    // Check if current user is indeed the receiver
    if (proposal.receiverId.toString() !== req.user.id.toString()) {
      return res.status(401).json({ success: false, message: 'Not authorized to respond to this request' });
    }

    if (!isInterest) {
      proposal.status = status;
      await proposal.save();
    }

    // If accepted, automatically create a conversation chat between them.
    let conversation = null;
    if (status === 'Accepted') {
      conversation = await Conversation.findOne({
        participants: { $all: [proposal.senderId, proposal.receiverId] }
      });

      if (!conversation) {
        conversation = await Conversation.create({
          participants: [proposal.senderId, proposal.receiverId],
          lastMessage: 'Proposal accepted. You can now chat direct.',
          lastMessageTime: new Date()
        });
      }
    }

    // Create Notification for the sender
    await Notification.create({
      userId: proposal.senderId,
      title: `Proposal ${status} 💌`,
      message: `${req.user.fullName} has ${status.toLowerCase()} your matrimonial proposal.`
    });
    sendPush(proposal.senderId, {
      title: `Proposal ${status} 💌`,
      body: `${req.user.fullName} has ${status.toLowerCase()} your proposal.`,
      type: 'proposal_response',
      data: {
        proposalId: proposal._id,
        status,
        conversationId: conversation?._id || '',
        senderId: req.user.id,
        senderName: req.user.fullName
      }
    }).catch((error) => console.error('Proposal response push failed:', error.message));

    if (req.io) {
      req.io.to(proposal.senderId.toString()).emit('proposalUpdated', proposal);
    }

    res.status(200).json({
      success: true,
      message: `Proposal ${status.toLowerCase()} successfully`,
      data: proposal
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Withdraw/Cancel a sent proposal
// @route   DELETE /api/proposals/withdraw/:proposalId
// @access  Private
exports.withdrawProposal = async (req, res) => {
  try {
    const { proposalId } = req.params;

    if (!proposalId) {
      return res.status(400).json({ success: false, message: 'Proposal ID is required' });
    }

    const proposal = await Proposal.findById(proposalId);
    if (!proposal) {
      return res.status(404).json({ success: false, message: 'Proposal not found' });
    }

    // Only the sender can withdraw
    if (proposal.senderId.toString() !== req.user.id) {
      return res.status(403).json({ success: false, message: 'You can only withdraw your own proposals' });
    }

    // Only pending proposals can be withdrawn
    if (proposal.status !== 'Pending') {
      return res.status(400).json({ success: false, message: `Cannot withdraw a proposal that is already ${proposal.status}` });
    }

    await Proposal.findByIdAndDelete(proposalId);

    // Notify the receiver via socket
    if (req.io) {
      req.io.to(proposal.receiverId.toString()).emit('proposalUpdated', { withdrawn: true, proposalId });
    }

    res.status(200).json({
      success: true,
      message: 'Proposal withdrawn successfully'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, message: error.message });
  }
};
