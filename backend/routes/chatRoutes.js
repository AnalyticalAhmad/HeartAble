const express = require('express');
const router = express.Router();
const { getConversations, getMessages } = require('../controllers/chatController');
const { protect } = require('../middleware/auth');

router.get('/conversations', protect, getConversations);
router.get('/messages/:convId', protect, getMessages);

module.exports = router;
