
const express = require('express');
const router = express.Router();

const { sql, connectDB } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');

// Confirm that the logged-in user is an approved Admin.
async function getApprovedAdmin(req) {
  const uid =
    req.user?.uid ||
    req.user?.user_id ||
    req.user?.sub;

  if (!uid || req.user?.admin !== true) {
    return false;
  }

  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID
      FROM dbo.Users
      WHERE FirebaseUID = @uid
        AND LOWER(Role) = 'admin'
        AND Approved = 1
    `);

  return result.recordset.length > 0;
}

// GET all projects for Admin.
router.get('/', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request().query(`
      SELECT
        ProjectID,
        Name,
        Description,
        Category,
        Location,
        Municipality,
        WardNumber,
        Budget,
        Progress,
        Status,
        StartDate,
        EndDate,
        ImageURL,
        CreatedBy,
        CreatedAt
      FROM dbo.Projects
      ORDER BY CreatedAt DESC
    `);

    return res.json({
      success: true,
      projects: result.recordset,
    });
  } catch (error) {
    console.error('Get admin projects error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve projects.',
      error: error.message,
    });
  }
});

module.exports = router;
