const express = require('express');
const cors = require('cors');
require('dotenv').config();
const app = express();
const PORT = process.env.PORT || 5000;
app.use(cors());
app.use(express.json());
app.get('/api/health', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'PulseFit API is running successfully.',
    timestamp: new Date().toISOString(),
  });
});
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'API endpoint not found.',
  });
});
app.listen(PORT, () => {
  console.log(`PulseFit API running at http://localhost:${PORT}`);
});
