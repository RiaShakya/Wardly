
const express = require('express');
const { sql, connectDB } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');

const router = express.Router();

// REGISTER CITIZEN PROFILE
router.post('/register-profile', verifyToken, async (req, res) => {
  try {
    const { fullName, phone, municipality, wardNumber, address } = req.body;

    const firebaseUID = req.user.uid;
    const email = req.user.email;

    if (!fullName || !email) {
      return res.status(400).json({
        success: false,
        message: 'Full name and Firebase email are required.',
      });
    }

    const pool = await connectDB();

    // Check whether this Firebase user already has a SQL profile.
    const existingUser = await pool.request()
      .input('FirebaseUID', sql.NVarChar(128), firebaseUID)
      .query(`
        SELECT FirebaseUID, FullName, Email, Role,
               Phone, Municipality, WardNumber, Address, Approved
        FROM Users
        WHERE FirebaseUID = @FirebaseUID
      `);

    if (existingUser.recordset.length > 0) {
      return res.status(200).json({
        success: true,
        message: 'User profile already exists.',
        user: existingUser.recordset[0],
      });
    }

    // Public registration always creates a Citizen.
    const result = await pool.request()
      .input('FirebaseUID', sql.NVarChar(128), firebaseUID)
      .input('FullName', sql.NVarChar(150), fullName.trim())
      .input('Email', sql.NVarChar(255), email)
      .input('Phone', sql.NVarChar(30), phone || null)
      .input('Municipality', sql.NVarChar(150), municipality || null)
      .input('WardNumber', sql.NVarChar(30), wardNumber || null)
      .input('Address', sql.NVarChar(sql.MAX), address || null)
      .query(`
        INSERT INTO Users (
          FirebaseUID,
          FullName,
          Email,
          Phone,
          Role,
          Municipality,
          WardNumber,
          Address,
          Approved
        )
        OUTPUT INSERTED.*
        VALUES (
          @FirebaseUID,
          @FullName,
          @Email,
          @Phone,
          'Citizen',
          @Municipality,
          @WardNumber,
          @Address,
          1
        )
      `);

    res.status(201).json({
      success: true,
      message: 'Citizen profile created successfully.',
      user: result.recordset[0],
    });

  } catch (error) {
    console.error('Register profile error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to create user profile.',
    });
  }
});


// GET LOGGED-IN USER PROFILE
router.get('/me', verifyToken, async (req, res) => {
  try {
    const pool = await connectDB();

    const result = await pool.request()
      .input('FirebaseUID', sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT FirebaseUID, FullName, Email, Phone,
               Role, Municipality, WardNumber,
               Address, Approved, CreatedAt, UpdatedAt
        FROM Users
        WHERE FirebaseUID = @FirebaseUID
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User profile not found. Please register your profile.',
      });
    }

    res.json({
      success: true,
      user: result.recordset[0],
    });

  } catch (error) {
    console.error('Get profile error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to retrieve user profile.',
    });
  }
});


// UPDATE LOGGED-IN USER PROFILE
router.put('/me', verifyToken, async (req, res) => {
  try {
    const { fullName, phone, municipality, wardNumber, address } = req.body;

    if (
      fullName === undefined &&
      phone === undefined &&
      municipality === undefined &&
      wardNumber === undefined &&
      address === undefined
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please provide at least one profile field to update.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('FirebaseUID', sql.NVarChar(128), req.user.uid)
      .input('FullName', sql.NVarChar(150), fullName === undefined ? null : fullName.trim())
      .input('Phone', sql.NVarChar(30), phone === undefined ? null : phone)
      .input('Municipality', sql.NVarChar(150), municipality === undefined ? null : municipality)
      .input('WardNumber', sql.NVarChar(30), wardNumber === undefined ? null : wardNumber)
      .input('Address', sql.NVarChar(sql.MAX), address === undefined ? null : address)
      .query(`
        UPDATE Users
        SET
          FullName = COALESCE(@FullName, FullName),
          Phone = CASE WHEN @Phone IS NULL THEN Phone ELSE @Phone END,
          Municipality = CASE WHEN @Municipality IS NULL THEN Municipality ELSE @Municipality END,
          WardNumber = CASE WHEN @WardNumber IS NULL THEN WardNumber ELSE @WardNumber END,
          Address = CASE WHEN @Address IS NULL THEN Address ELSE @Address END,
          UpdatedAt = SYSUTCDATETIME()
        OUTPUT INSERTED.*
        WHERE FirebaseUID = @FirebaseUID
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User profile not found.',
      });
    }

    res.json({
      success: true,
      message: 'Profile updated successfully.',
      user: result.recordset[0],
    });

  } catch (error) {
    console.error('Update profile error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to update user profile.',
    });
  }
});

module.exports = router;
