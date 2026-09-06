const express = require('express');
const http = require('http');
const socketio = require('socket.io');
const cors = require('cors');
const path = require('path');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const connectDB = async () => {
  const connect = require('./config/db');
  await connect();
  await seedAdmin();
};

const seedAdmin = async () => {
  try {
    const User = require('./models/User');
    const adminExists = await User.findOne({ role: 'Admin' });
    if (!adminExists) {
      const email = process.env.ADMIN_EMAIL || 'admin@heartable.com';
      const password = process.env.ADMIN_PASSWORD || 'adminpassword123';
      await User.create({
        fullName: 'HeartAble Admin',
        email: email,
        mobileNumber: '0000000000',
        password: password,
        role: 'Admin',
        verificationStatus: 'Verified'
      });
      console.log(`Default Admin account seeded: ${email} / ${password}`);
    }
  } catch (error) {
    console.error('Failed to seed admin account:', error);
  }
};

// Route imports
const authRoutes = require('./routes/authRoutes');
const profileRoutes = require('./routes/profileRoutes');
const proposalRoutes = require('./routes/proposalRoutes');
const chatRoutes = require('./routes/chatRoutes');
const reportRoutes = require('./routes/reportRoutes');
const adminRoutes = require('./routes/adminRoutes');

// Import message models for socket persistence
const Message = require('./models/Message');
const Conversation = require('./models/Conversation');
const User = require('./models/User');
const Profile = require('./models/Profile');
const { sendPush } = require('./utils/pushNotifications');

const app = express();
const server = http.createServer(app);

// Configure Socket.io with CORS
const io = socketio(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST']
  }
});

// Middleware
app.use((req, res, next) => {
  req.io = io;
  next();
});
app.use(cors());
app.use(express.json());

// Set static folder for uploaded profile images
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Mount routes
app.use('/api/auth', authRoutes);
app.use('/api/profiles', profileRoutes);
app.use('/api/proposals', proposalRoutes);
app.use('/api/chat', chatRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/admin', adminRoutes);

// Simple status route
app.get('/', (req, res) => {
  res.json({ status: 'HeartAble REST API is running successfully' });
});

io.use(async (socket, next) => {
  try {
    const token = socket.handshake.auth?.token;
    if (!token) return next(new Error('Authentication required'));

    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'heartable_jwt_secret_key_123');
    if (decoded.type === 'refresh') return next(new Error('Invalid socket token'));

    const user = await User.findById(decoded.id).select('accountStatus tokenVersion');
    if (!user || user.accountStatus === 'Blocked' || (decoded.version !== undefined && user.tokenVersion !== decoded.version)) {
      return next(new Error('Session is no longer valid'));
    }

    socket.userId = user.id;
    next();
  } catch (_) {
    next(new Error('Invalid socket token'));
  }
});

// Real-time Chat Socket handlers
io.on('connection', (socket) => {
  console.log(`Socket Connected: ${socket.id}`);

  // User joins a specific conversation room
  socket.on('join', ({ conversationId }) => {
    socket.join(conversationId);
    console.log(`Socket ${socket.id} joined room: ${conversationId}`);
  });

  // User joins their global room for system alerts/proposals
  socket.on('joinGlobal', ({ userId }) => {
    socket.join(userId);
    console.log(`Socket ${socket.id} joined global room: ${userId}`);
  });

  // User sends message
  socket.on('sendMessage', async ({ conversationId, messageText, messageType }) => {
    try {
      // 1. Save message to Database
      const message = await Message.create({
        conversationId,
        senderId: socket.userId,
        messageText,
        messageType: messageType || 'Text',
        readStatus: false
      });

      // 2. Update Conversation with latest details
      const conversation = await Conversation.findByIdAndUpdate(
        conversationId, 
        {
          lastMessage: messageText,
          lastMessageTime: new Date(),
          lastMessageSenderId: socket.userId
        },
        { new: true } // Return updated doc
      );

      // 3. Broadcast message to all users in the conversation room
      io.to(conversationId).emit('message', message);

      // 4. Alert recipient globally
      if (conversation && conversation.participants) {
        const recipients = conversation.participants.filter(p => p.toString() !== socket.userId.toString());
        const [sender, senderProfile] = await Promise.all([
          User.findById(socket.userId).select('fullName').lean(),
          Profile.findOne({ userId: socket.userId }).select('profilePicture').lean()
        ]);
        const alertPayload = {
          conversationId: conversationId.toString(),
          messageId: message._id.toString(),
          senderId: socket.userId.toString(),
          senderName: sender?.fullName || 'HeartAble member',
          senderPhoto: senderProfile?.profilePicture || '',
          body: messageText
        };

        await Promise.all(recipients.map(async (recipientId) => {
          io.to(recipientId.toString()).emit('newMessageAlert', alertPayload);
          try {
            await sendPush(recipientId, {
              title: alertPayload.senderName,
              body: messageText,
              type: 'chat',
              data: alertPayload
            });
          } catch (error) {
            console.error('Chat push failed:', error.message);
          }
        }));
      }
    } catch (error) {
      console.error('Error handling socket message:', error);
      socket.emit('error', { message: 'Failed to send message' });
    }
  });

  // User disconnects
  socket.on('disconnect', () => {
    console.log(`Socket Disconnected: ${socket.id}`);
  });
});

const PORT = process.env.PORT || 5000;

const startServer = async () => {
  await connectDB();
  server.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
  });
};

startServer();
