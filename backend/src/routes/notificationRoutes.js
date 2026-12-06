
const express = require('express');
const router = express.Router();

const verifyToken = require('../middleware/authMiddleware');
const { sql, connectDB } = require('../config/db');

// All notification routes require authentication
router.use(verifyToken);


// 1. GET ALL NOTIFICATIONS FOR LOGGED-IN USER
router.get('/', async (req, res) => {
  try {
    const pool = await connectDB();

    const result = await pool.request()
      .input('RecipientID', sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT TOP 100
          NotificationID,
          RecipientID,
          Title,
          Message,
          Type,
          RelatedID,
          IsRead,
          CreatedAt
        FROM Notifications
        WHERE RecipientID = @RecipientID
        ORDER BY CreatedAt DESC
      `);

    res.json({
      success: true,
      notifications: result.recordset,
    });

  } catch (error) {
    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Unable to fetch notifications',
    });
  }
});


// 2. GET UNREAD NOTIFICATION COUNT
router.get('/unread-count', async (req, res) => {
  try {
    const pool = await connectDB();

    const result = await pool.request()
      .input('RecipientID', sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT COUNT(*) AS UnreadCount
        FROM Notifications
        WHERE RecipientID = @RecipientID
          AND IsRead = 0
      `);

    res.json({
      success: true,
      unreadCount: result.recordset[0].UnreadCount,
    });

  } catch (error) {
    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Unable to fetch unread count',
    });
  }
});


// 3. MARK ONE NOTIFICATION AS READ
router.patch('/:id/read', async (req, res) => {
  try {
    const notificationId = Number(req.params.id);

    if (!Number.isSafeInteger(notificationId) || notificationId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid notification ID',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('NotificationID', sql.BigInt, notificationId)
      .input('RecipientID', sql.NVarChar(128), req.user.uid)
      .query(`
        UPDATE Notifications
        SET IsRead = 1
        WHERE NotificationID = @NotificationID
          AND RecipientID = @RecipientID
      `);

    if (result.rowsAffected[0] === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notification not found',
      });
    }

    res.json({
      success: true,
      message: 'Notification marked as read',
    });

  } catch (error) {
    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Unable to update notification',
    });
  }
});


// 4. MARK ALL NOTIFICATIONS AS READ
router.patch('/read-all', async (req, res) => {
  try {
    const pool = await connectDB();

    await pool.request()
      .input('RecipientID', sql.NVarChar(128), req.user.uid)
      .query(`
        UPDATE Notifications
        SET IsRead = 1
        WHERE RecipientID = @RecipientID
          AND IsRead = 0
      `);

    res.json({
      success: true,
      message: 'All notifications marked as read',
    });

  } catch (error) {
    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Unable to update notifications',
    });
  }
});

module.exports = router;
