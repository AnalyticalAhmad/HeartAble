const fs = require('fs');
const path = require('path');

async function testUpload() {
  try {
    const email = `test_${Date.now()}@test.com`;
    const regRes = await fetch('http://localhost:5001/api/auth/register', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fullName: 'Test User',
        email: email,
        password: 'password123',
        mobileNumber: `${Date.now()}`,
        role: 'User'
      })
    });
    
    const regData = await regRes.json();
    const token = regData.data.token;

    const dummyPath = path.join(__dirname, 'dummy.jpg');
    fs.writeFileSync(dummyPath, Buffer.from('dummy image content'));

    const formData = new FormData();
    // Simulate Dio's default behavior by setting the MIME type to application/octet-stream
    const blob = new Blob([fs.readFileSync(dummyPath)], { type: 'application/octet-stream' });
    formData.append('photo', blob, 'dummy.jpg'); // or without extension

    const uploadRes = await fetch('http://localhost:5001/api/profiles/photo', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token}`
      },
      body: formData
    });

    const text = await uploadRes.text();
    console.log('Upload response octet-stream:', text);
    fs.unlinkSync(dummyPath);
    
  } catch (err) {
    console.error('Error:', err);
  }
}

testUpload();
