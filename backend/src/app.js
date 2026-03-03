require('dotenv').config();
const express = require('express');
const cors = require('cors');

const tasksRouter = require('./routes/tasks');

const app = express();

app.use(cors());
app.use(express.json());

// ---------------------------------------------------------------------------
// Routes
// ---------------------------------------------------------------------------

app.use('/api/tasks', tasksRouter);

// ---------------------------------------------------------------------------
// Global error-handling middleware
// Must be registered last (4-argument signature).
// Reads err.code and err.status set by the Service layer.
// ---------------------------------------------------------------------------

app.use((err, _req, res, _next) => {
  const status = err.status || 500;
  const code = err.code || 'INTERNAL_ERROR';
  const message = status === 500 ? 'An unexpected error occurred' : err.message;

  if (status === 500) {
    console.error(`${new Date().toISOString()} | server | ERROR | ${err.message}`);
  }

  res.status(status).json({ success: false, error: code, message });
});

// ---------------------------------------------------------------------------
// Server
// ---------------------------------------------------------------------------

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`${new Date().toISOString()} | server | INFO | Running on port ${PORT}`);
});

module.exports = app;
