const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    const conn = await mongoose.connect(
      process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/heartable',
      { serverSelectionTimeoutMS: 10000 }
    );
    console.log(`MongoDB Connected: ${conn.connection.host}`);
  } catch (error) {
    console.error(`MongoDB connection failed: ${error.message}`);
    console.error('For local development, make sure MongoDB is running on 127.0.0.1:27017.');
    process.exit(1);
  }
};

module.exports = connectDB;
