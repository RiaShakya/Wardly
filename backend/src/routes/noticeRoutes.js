
const express = require('express');
const router = express.Router();

const verifyToken = require('../middleware/authMiddleware');
const { sql, connectDB } = require('../config/db');

// ==========================================
// COMMON HELPERS
// ==========================================

function getUserId(req) {
  return req.user?.uid || req.user?.user_id || req.user?.sub;
}

async function getApprovedOfficer(req) {
  const uid = getUserId(req);
  if (!uid) return null;

  const pool = await connectDB();

  const result = await pool.request()
    .input('FirebaseUID', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID, Role, Municipality, WardNumber, Approved
      FROM dbo.Users
      WHERE FirebaseUID = @FirebaseUID
        AND LOWER(Role) = 'officer'
        AND Approved = 1
    `);

  return result.recordset[0] || null;
}

async function getApprovedAdmin(req) {
  const uid = getUserId(req);

  if (!uid || req.user?.admin !== true) {
    return false;
  }

  const pool = await connectDB();

  const result = await pool.request()
    .input('FirebaseUID', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID
      FROM dbo.Users
      WHERE FirebaseUID = @FirebaseUID
        AND LOWER(Role) = 'admin'
        AND Approved = 1
    `);

  return result.recordset.length > 0;
}

function validNoticeId(value) {
  const id = Number(value);
  return Number.isSafeInteger(id) && id > 0 ? id : null;
}

// ==========================================
// CITIZEN: GET PUBLISHED NOTICES
// GET /api/notices
// ==========================================

router.get('/', verifyToken, async (req, res) => {
  try {
    const uid = getUserId(req);
    if (!uid) {
      return res.status(401).json({
        success: false,
        message: 'User authentication is required.',
      });
    }

    const pool = await connectDB();

    const userResult = await pool.request()
      .input('FirebaseUID', sql.NVarChar(128), uid)
      .query(`
        SELECT Role, Municipality, WardNumber
        FROM dbo.Users
        WHERE FirebaseUID = @FirebaseUID
      `);

    const user = userResult.recordset[0];

    if (!user || String(user.Role).toLowerCase() !== 'citizen') {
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
        FROM dbo.Notices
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
// ADMIN: GET ALL NOTICES
// GET /api/notices/admin
// ==========================================

router.get('/admin', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Only approved admins can manage all notices.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request().query(`
      SELECT *
      FROM dbo.Notices
      ORDER BY CreatedAt DESC
    `);

    res.json({
      success: true,
      notices: result.recordset,
    });
  } catch (error) {
    console.error('Admin notices error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to retrieve notices.',
    });
  }
});

// ==========================================
// ADMIN: CREATE NOTICE
// POST /api/notices/admin
// ==========================================

router.post('/admin', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Only approved admins can create notices.',
      });
    }

    const title = String(req.body.title || '').trim();
    const message = String(req.body.message || '').trim();
    const municipality = String(req.body.municipality || '').trim();
    const wardNumber =
      req.body.wardNumber == null ||
      String(req.body.wardNumber).trim() === ''
        ? null
        : String(req.body.wardNumber).trim();

    const published =
      req.body.published === true ||
      String(req.body.published).toLowerCase() === 'true';

    if (!title || !message || !municipality) {
      return res.status(400).json({
        success: false,
        message: 'Title, message, and municipality are required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('Title', sql.NVarChar(200), title)
      .input('Message', sql.NVarChar(sql.MAX), message)
      .input('Municipality', sql.NVarChar(150), municipality)
      .input('WardNumber', sql.NVarChar(30), wardNumber)
      .input('CreatedBy', sql.NVarChar(128), getUserId(req))
      .input('Published', sql.Bit, published)
      .query(`
        INSERT INTO dbo.Notices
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
          @Published,
          SYSUTCDATETIME()
        )
      `);

    res.status(201).json({
      success: true,
      message: 'Notice created successfully.',
      notice: result.recordset[0],
    });
  } catch (error) {
    console.error('Admin create notice error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to create notice.',
    });
  }
});

// ==========================================
// ADMIN: UPDATE NOTICE
// PUT /api/notices/admin/:id
// ==========================================

router.put('/admin/:id', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Only approved admins can update notices.',
      });
    }

    const noticeId = validNoticeId(req.params.id);
    const title = String(req.body.title || '').trim();
    const message = String(req.body.message || '').trim();
    const municipality = String(req.body.municipality || '').trim();

    const wardNumber =
      req.body.wardNumber == null ||
      String(req.body.wardNumber).trim() === ''
        ? null
        : String(req.body.wardNumber).trim();

    const published =
      req.body.published === true ||
      String(req.body.published).toLowerCase() === 'true';

    if (!noticeId) {
      return res.status(400).json({
        success: false,
        message: 'Invalid notice ID.',
      });
    }

    if (!title || !message || !municipality) {
      return res.status(400).json({
        success: false,
        message: 'Title, message, and municipality are required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('NoticeID', sql.BigInt, noticeId)
      .input('Title', sql.NVarChar(200), title)
      .input('Message', sql.NVarChar(sql.MAX), message)
      .input('Municipality', sql.NVarChar(150), municipality)
      .input('WardNumber', sql.NVarChar(30), wardNumber)
      .input('Published', sql.Bit, published)
      .query(`
        UPDATE dbo.Notices
        SET Title = @Title,
            Message = @Message,
            Municipality = @Municipality,
            WardNumber = @WardNumber,
            Published = @Published
        OUTPUT INSERTED.*
        WHERE NoticeID = @NoticeID
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notice not found.',
      });
    }

    res.json({
      success: true,
      message: 'Notice updated successfully.',
      notice: result.recordset[0],
    });
  } catch (error) {
    console.error('Admin update notice error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to update notice.',
    });
  }
});

// ==========================================
// ADMIN: DELETE NOTICE
// DELETE /api/notices/admin/:id
// ==========================================

router.delete('/admin/:id', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Only approved admins can delete notices.',
      });
    }

    const noticeId = validNoticeId(req.params.id);

    if (!noticeId) {
      return res.status(400).json({
        success: false,
        message: 'Invalid notice ID.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('NoticeID', sql.BigInt, noticeId)
      .query(`
        DELETE FROM dbo.Notices
        WHERE NoticeID = @NoticeID
      `);

    if (result.rowsAffected[0] === 0) {
      return res.status(404).json({
        success: false,
        message: 'Notice not found.',
      });
    }

    res.json({
      success: true,
      message: 'Notice deleted successfully.',
    });
  } catch (error) {
    console.error('Admin delete notice error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to delete notice.',
    });
  }
});

// ==========================================
// OFFICER: GET OWN WARD NOTICES
// GET /api/notices/officer
// ==========================================

router.get('/officer', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req);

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
        FROM dbo.Notices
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
    const officer = await getApprovedOfficer(req);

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
      .input('CreatedBy', sql.NVarChar(128), getUserId(req))
      .query(`
        INSERT INTO dbo.Notices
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
    console.error('Officer create notice error:', error);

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
    const officer = await getApprovedOfficer(req);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can edit notices.',
      });
    }

    const noticeId = validNoticeId(req.params.id);
    const title = String(req.body.title || '').trim();
    const message = String(req.body.message || '').trim();

    if (!noticeId) {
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
        UPDATE dbo.Notices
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
    console.error('Officer update notice error:', error);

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
    const officer = await getApprovedOfficer(req);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can delete notices.',
      });
    }

    const noticeId = validNoticeId(req.params.id);

    if (!noticeId) {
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
        DELETE FROM dbo.Notices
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
    console.error('Officer delete notice error:', error);

    res.status(500).json({
      success: false,
      message: 'Unable to delete notice.',
    });
  }
});

module.exports = router;
