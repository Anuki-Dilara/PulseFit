require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/database');
const workoutRoutes = require('./routes/workoutRoutes');
const authRoutes = require('./routes/authRoutes');
const workoutHistoryRoutes = require('./routes/workoutHistoryRoutes');
const app = express();
const PORT = process.env.PORT || 5000;
app.use(cors());
app.use(express.json());
app.get('/api/health', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'PulseFit API is running successfully.',
  });
});
app.use('/api/auth', authRoutes);
app.use('/api/workouts', workoutRoutes);
app.use('/api/workout-history', workoutHistoryRoutes);
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API endpoint not found.',
  });
});
const startServer = async () => {
  try {
    await connectDB();
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`PulseFit API running at http://localhost:${PORT}`);
    });
  } catch (error) {
    console.error('Unable to start PulseFit backend.', error);
    process.exit(1);
  }
};
startServer();
