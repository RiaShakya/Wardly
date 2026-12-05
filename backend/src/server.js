
const express = require("express");
const cors = require("cors");
require("dotenv").config();

const { db } = require("./config/firebase");
const verifyToken = require("./middleware/authMiddleware");
const reportRoutes = require("./routes/reportRoutes");

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use("/api/reports", reportRoutes);

// Home route
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Wardly Backend API is running",
  });
});

// Firebase database connection test
app.get("/api/db-check", async (req, res) => {
  try {
    await db.collection("users").limit(1).get();

    res.json({
      success: true,
      message: "Firebase Firestore connected successfully",
    });
  } catch (error) {
    console.error("Firestore connection error:", error.message);

    res.status(500).json({
      success: false,
      message: "Firebase Firestore connection failed",
    });
  }
});

// Protected user information route
app.get("/api/me", verifyToken, (req, res) => {
  res.json({
    success: true,
    message: "Authentication successful",
    user: {
      uid: req.user.uid,
      email: req.user.email || null,
    },
  });
});

// Start server
const PORT = process.env.PORT || 5000;

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Wardly backend running on port ${PORT}`);
});
