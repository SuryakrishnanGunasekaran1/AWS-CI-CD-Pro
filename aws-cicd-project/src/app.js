const express = require('express');
const path = require('path');
const app = express();

const PORT = process.env.PORT || 3000;

// Serve static files
app.use(express.static(path.join(__dirname, '../public')));

// Health check endpoint (used by CodeDeploy)
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'OK',
    message: 'App is running',
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0'
  });
});

// API endpoint
app.get('/api/info', (req, res) => {
  res.json({
    app: 'AWS CI/CD Demo App',
    deployed_by: 'AWS CodePipeline',
    environment: process.env.NODE_ENV || 'production',
    uptime: process.uptime() + ' seconds'
  });
});

// Serve index.html for all other routes
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, '../public/index.html'));
});

app.listen(PORT, () => {
  console.log(`✅ Server running on port ${PORT}`);
  console.log(`🚀 Deployed via AWS CodePipeline`);
});

module.exports = app;
