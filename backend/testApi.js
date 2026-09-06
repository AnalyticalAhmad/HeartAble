const jwt = require('jsonwebtoken');
require('dotenv').config();
const token = jwt.sign({ id: '6a3fa79d443406b03e454754', role: 'User' }, process.env.JWT_SECRET);

const http = require('http');
http.get('http://127.0.0.1:5001/api/profiles/user/6a3e1d7638e5652c26eb508e', {
  headers: { 'Authorization': 'Bearer ' + token }
}, (res) => {
  let data = '';
  res.on('data', chunk => data += chunk);
  res.on('end', () => console.log(JSON.parse(data)));
});
