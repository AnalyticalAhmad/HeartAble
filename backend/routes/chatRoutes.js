const express = require('express');
const router = express.Router();
const { getConversations, getMessages, markMessagesRead } = require('../controllers/chatController');
const { protect } = require('../middleware/auth');

router.get('/conversations', protect, getConversations);
router.get('/messages/:convId', protect, getMessages);
router.put('/messages/:convId/read', protect, markMessagesRead);

module.exports = router;
