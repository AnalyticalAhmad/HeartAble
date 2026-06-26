const express = require('express');
const router = express.Router();
const { sendProposal, getProposals, respondToProposal, withdrawProposal } = require('../controllers/proposalController');
const { protect } = require('../middleware/auth');

router.post('/send', protect, sendProposal);
router.get('/inbox', protect, getProposals);
router.put('/respond', protect, respondToProposal);
router.delete('/withdraw/:proposalId', protect, withdrawProposal);

module.exports = router;
