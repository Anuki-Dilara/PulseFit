const workoutRoutes = require('./routes/workoutRoutes');
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/database');
require('dotenv').config();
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

app.use('/api/workouts', workoutRoutes);
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API endpoint not found.',
  });
});
const startServer = async () => {
  try {
    await connectDB();
    app.listen(PORT, () => {
      console.log(`PulseFit API running at http://localhost:${PORT}`);
    });
  } catch (error) {
    console.error('Unable to start PulseFit backend.');
    process.exit(1);
  }
};
startServer();
