
const express = require('express');
const cors = require('cors');
require('dotenv').config();

const verifyToken = require('./middleware/authMiddleware');
const { connectDB } = require('./config/db');
const userRoutes = require('./routes/userRoutes');
const locationRoutes = require('./routes/locationRoutes');
const reportRoutes = require('./routes/reportRoutes');
const notificationRoutes = require('./routes/notificationRoutes');
const workerRoutes = require('./routes/workerRoutes');
const noticeRoutes = require('./routes/noticeRoutes');
const categoryRoutes = require('./routes/categoryRoutes');
const projectRoutes = require('./routes/projectRoutes');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use('/api/users', userRoutes);
app.use('/api/locations', locationRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/notifications', notificationRoutes);
app.use('/api/workers', workerRoutes);
app.use('/api/notices', noticeRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/projects', projectRoutes);

// Home route
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'Wardly Backend API is running!',
  });
});

// SQL Server connection test
app.get('/api/db-check', async (req, res) => {
  try {
    const pool = await connectDB();

    const result = await pool.request().query(
      'SELECT DB_NAME() AS databaseName'
    );

    res.json({
      success: true,
      message: 'SQL Server connected successfully!',
      database: result.recordset[0].databaseName,
    });
  } catch (error) {
    console.error('SQL connection error:', error.message);

    res.status(500).json({
      success: false,
      message: 'SQL Server connection failed',
      error: error.message,
    });
  }
});

// Protected user information route
app.get('/api/me', verifyToken, (req, res) => {
  res.json({
    success: true,
    message: 'Firebase authentication successful!',
    user: {
      uid: req.user.uid,
      email: req.user.email || null,
    },
  });
});

// Start server
const PORT = process.env.PORT || 5000;

app.get('/api/db-check', async (req, res) => {
  try {
    const pool = await connectDB();

    const result = await pool.request().query(
      'SELECT DB_NAME() AS databaseName'
    );

    res.json({
      success: true,
      message: 'SQL Server connected successfully!',
      database: result.recordset[0].databaseName,
    });
  } catch (error) {
    console.error('SQL connection error:', error.message);

    res.status(500).json({
      success: false,
      message: 'SQL Server connection failed',
      error: error.message,
    });
  }
});


app.listen(PORT, '0.0.0.0', () => {
  console.log(`Wardly backend running on port ${PORT}`);
});
