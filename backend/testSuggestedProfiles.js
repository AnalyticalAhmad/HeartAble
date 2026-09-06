const mongoose = require('mongoose');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const http = require('http');

// Authenticate as ahmad (the receiver)
// I need Ahmad's ID. Wait, Ahmad's ID from earlier is 6a3e1d7638e5652c26eb508e?
// No, the new accounts were deleted! 
// Let's use the receiver of the new interest in DB: 6a3fb7c5ee6f7504ef4e37f4 (from my db dump!)

const token = jwt.sign({ id: '6a3fb7c5ee6f7504ef4e37f4', role: 'User' }, process.env.JWT_SECRET);

http.get('http://127.0.0.1:5001/api/profiles/suggested', {
  headers: { 'Authorization': 'Bearer ' + token }
}, (res) => {
  let data = '';
  res.on('data', chunk => data += chunk);
  res.on('end', () => {
    const json = JSON.parse(data);
    const suggestions = json.data;
    suggestions.forEach(s => {
      console.log(`Profile: ${s.profile.userId.fullName}, hasLikedMe: ${s.hasLikedMe}, isLiked: ${s.isLiked}`);
    });
    process.exit(0);
  });
});
