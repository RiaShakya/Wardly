
const express = require('express');
const router = express.Router();

const verifyToken = require('../middleware/authMiddleware');
const { sql, connectDB } = require('../config/db');

// Get the approved officer's SQL Server profile
const getApprovedOfficer = async (uid) => {
  const pool = await connectDB();

  const result = await pool.request()
    .input('FirebaseUID', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID, Role, Municipality, WardNumber, Approved
      FROM Users
      WHERE FirebaseUID = @FirebaseUID
        AND LOWER(Role) = 'officer'
        AND Approved = 1
    `);

  return result.recordset[0] || null;
};

// Check whether a notice belongs to this officer's ward
const officerOwnsNotice = (notice, officer) => {
  return (
    notice.Municipality === officer.Municipality &&
    String(notice.WardNumber || '') ===
      String(officer.WardNumber || '')
  );
};

// ==========================================
// CITIZEN: GET PUBLISHED NOTICES
// GET /api/notices
// ==========================================
router.get('/', verifyToken, async (req, res) => {
  try {
    const pool = await connectDB();

    const userResult = await pool.request()
      .input('FirebaseUID', sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT Role, Municipality, WardNumber
        FROM Users
        WHERE FirebaseUID = @FirebaseUID
      `);

    const user = userResult.recordset[0];

    if (!user || user.Role.toLowerCase() !== 'citizen') {
      return res.status(403).json({
        success: false,
        message: 'Only citizens can access this endpoint.',
      });
    }

    if (!user.Municipality || !user.WardNumber) {
      return res.status(400).json({
        success: false,
        message: 'Your municipality or ward is missing.',
      });
    }

    const result = await pool.request()
      .input('Municipality', sql.NVarChar(150), user.Municipality)
      .input('WardNumber', sql.NVarChar(30), user.WardNumber)
      .query(`
        SELECT *
        FROM Notices
        WHERE Published = 1
          AND Municipality = @Municipality
          AND (
            WardNumber IS NULL
            OR WardNumber = @WardNumber
          )
        ORDER BY CreatedAt DESC
      `);

    res.json({
      success: true,
      notices: result.recordset,
    });
  } catch (error) {
    console.error('Citizen notices error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to retrieve notices.',
    });
  }
});

// ==========================================
// OFFICER: GET OWN WARD NOTICES
// GET /api/notices/officer
// ==========================================
router.get('/officer', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can access notices.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('Municipality', sql.NVarChar(150), officer.Municipality)
      .input('WardNumber', sql.NVarChar(30), officer.WardNumber)
      .query(`
        SELECT *
        FROM Notices
        WHERE Municipality = @Municipality
          AND (
            WardNumber = @WardNumber
            OR WardNumber IS NULL
          )
        ORDER BY CreatedAt DESC
      `);

    res.json({
      success: true,
      notices: result.recordset,
    });
  } catch (error) {
    console.error('Officer notices error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to retrieve officer notices.',
    });
  }
});

// ==========================================
// OFFICER: CREATE NOTICE
// POST /api/notices
// ==========================================
router.post('/', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can publish notices.',
      });
    }

    const title = String(req.body.title || '').trim();
    const message = String(req.body.message || '').trim();

    if (!title || !message) {
      return res.status(400).json({
        success: false,
        message: 'Title and message are required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('Title', sql.NVarChar(200), title)
      .input('Message', sql.NVarChar(sql.MAX), message)
      .input('Municipality', sql.NVarChar(150), officer.Municipality)
      .input('WardNumber', sql.NVarChar(30), officer.WardNumber)
      .input('CreatedBy', sql.NVarChar(128), req.user.uid)
      .query(`
        INSERT INTO Notices
        (
          Title,
          Message,
          Municipality,
          WardNumber,
          CreatedBy,
          Published,
          CreatedAt
        )
        OUTPUT INSERTED.*
        VALUES
        (
          @Title,
          @Message,
          @Municipality,
          @WardNumber,
          @CreatedBy,
          1,
          SYSUTCDATETIME()
        )
      `);

    res.status(201).json({
      success: true,
      message: 'Notice published successfully.',
      notice: result.recordset[0],
    });
  } catch (error) {
    console.error('Create notice error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to publish notice.',
    });
  }
});

// ==========================================
// OFFICER: EDIT NOTICE
// PUT /api/notices/:id
// ==========================================
router.put('/:id', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can edit notices.',
      });
    }

    const noticeId = Number(req.params.id);
    const title = String(req.body.title || '').trim();
    const message = String(req.body.message || '').trim();

    if (!Number.isSafeInteger(noticeId) || noticeId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid notice ID.',
      });
    }

    if (!title || !message) {
      return res.status(400).json({
        success: false,
        message: 'Title and message are required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('NoticeID', sql.BigInt, noticeId)
      .input('Title', sql.NVarChar(200), title)
      .input('Message', sql.NVarChar(sql.MAX), message)
      .input('Municipality', sql.NVarChar(150), officer.Municipality)
      .input('WardNumber', sql.NVarChar(30), officer.WardNumber)
      .query(`
        UPDATE Notices
        SET Title = @Title,
            Message = @Message
        OUTPUT INSERTED.*
        WHERE NoticeID = @NoticeID
          AND Municipality = @Municipality
          AND (
            WardNumber = @WardNumber
            OR WardNumber IS NULL
          )
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notice not found in your ward.',
      });
    }

    res.json({
      success: true,
      message: 'Notice updated successfully.',
      notice: result.recordset[0],
    });
  } catch (error) {
    console.error('Update notice error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to update notice.',
    });
  }
});

// ==========================================
// OFFICER: DELETE NOTICE
// DELETE /api/notices/:id
// ==========================================
router.delete('/:id', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can delete notices.',
      });
    }

    const noticeId = Number(req.params.id);

    if (!Number.isSafeInteger(noticeId) || noticeId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid notice ID.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('NoticeID', sql.BigInt, noticeId)
      .input('Municipality', sql.NVarChar(150), officer.Municipality)
      .input('WardNumber', sql.NVarChar(30), officer.WardNumber)
      .query(`
        DELETE FROM Notices
        WHERE NoticeID = @NoticeID
          AND Municipality = @Municipality
          AND (
            WardNumber = @WardNumber
            OR WardNumber IS NULL
          )
      `);

    if (result.rowsAffected[0] === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notice not found in your ward.',
      });
    }

    res.json({
      success: true,
      message: 'Notice deleted successfully.',
    });
  } catch (error) {
    console.error('Delete notice error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to delete notice.',
    });
  }
});

module.exports = router;
