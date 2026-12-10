
const express = require('express');
const { sql, connectDB } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');

const router = express.Router();


// ==================================================
// REGISTER CITIZEN PROFILE
// ==================================================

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


// ==================================================
// GET LOGGED-IN USER PROFILE
// ==================================================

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


// ==================================================
// UPDATE LOGGED-IN USER PROFILE
// ==================================================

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
      .input(
        'FullName',
        sql.NVarChar(150),
        fullName === undefined ? null : fullName.trim(),
      )
      .input(
        'Phone',
        sql.NVarChar(30),
        phone === undefined ? null : phone,
      )
      .input(
        'Municipality',
        sql.NVarChar(150),
        municipality === undefined ? null : municipality,
      )
      .input(
        'WardNumber',
        sql.NVarChar(30),
        wardNumber === undefined ? null : wardNumber,
      )
      .input(
        'Address',
        sql.NVarChar(sql.MAX),
        address === undefined ? null : address,
      )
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
      message: 'Unable to update your profile.',
    });
  }
});


// ==================================================
// ADMIN AUTHORIZATION
// ==================================================

async function verifyAdmin(req, res, next) {
  try {
    const pool = await connectDB();

    const result = await pool.request()
      .input('FirebaseUID', sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT FirebaseUID, Role, Approved
        FROM Users
        WHERE FirebaseUID = @FirebaseUID
      `);

    if (result.recordset.length === 0) {
      return res.status(403).json({
        success: false,
        message: 'Admin profile not found.',
      });
    }

    const admin = result.recordset[0];

    const isAdmin =
      String(admin.Role || '').toLowerCase() === 'admin';

    const isApproved =
      admin.Approved === true || admin.Approved === 1;

    if (!isAdmin || !isApproved) {
      return res.status(403).json({
        success: false,
        message: 'Admin access denied.',
      });
    }

    next();

  } catch (error) {
    console.error('Admin authorization error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to verify admin access.',
    });
  }
}


// ==================================================
// ADMIN DASHBOARD DATA
// GET /api/users/admin/dashboard
// ==================================================

router.get('/admin/dashboard', verifyToken, verifyAdmin, async (req, res) => {
  try {
    const pool = await connectDB();

    const municipality = req.query.municipality || 'all';
    const ward = req.query.ward || 'all';

    const request = () => {
      return pool.request()
        .input('Municipality', sql.NVarChar(150), municipality)
        .input('WardNumber', sql.NVarChar(30), ward);
    };


    // --------------------------------------------------
    // USER STATISTICS
    // --------------------------------------------------

    const usersResult = await request().query(`
      SELECT
        COUNT(CASE
          WHEN LOWER(Role) = 'citizen' THEN 1
        END) AS TotalCitizens,

        COUNT(CASE
          WHEN LOWER(Role) = 'officer' THEN 1
        END) AS TotalOfficers,

        COUNT(CASE
          WHEN LOWER(Role) IN ('worker', 'field worker') THEN 1
        END) AS TotalWorkers,

        COUNT(CASE
          WHEN LOWER(Role) IN ('worker', 'field worker')
            AND Approved = 1 THEN 1
        END) AS ApprovedWorkers,

        COUNT(CASE
          WHEN LOWER(Role) IN ('worker', 'field worker')
            AND (Approved = 0 OR Approved IS NULL) THEN 1
        END) AS PendingWorkers,

        COUNT(*) AS TotalUsers

      FROM Users
      WHERE
        (@Municipality = 'all' OR Municipality = @Municipality)
        AND (@WardNumber = 'all' OR WardNumber = @WardNumber)
    `);


    // --------------------------------------------------
    // REPORT STATISTICS
    // --------------------------------------------------

    const reportsResult = await request().query(`
      SELECT
        COUNT(*) AS TotalReports,
        COUNT(CASE WHEN LOWER(Status) = 'pending' THEN 1 END) AS PendingReports,
        COUNT(CASE WHEN LOWER(Status) = 'in progress' THEN 1 END) AS InProgressReports,
        COUNT(CASE WHEN LOWER(Status) = 'resolved' THEN 1 END) AS ResolvedReports,
        COUNT(CASE WHEN LOWER(Status) = 'rejected' THEN 1 END) AS RejectedReports
      FROM Reports
      WHERE
        (@Municipality = 'all' OR Municipality = @Municipality)
        AND (@WardNumber = 'all' OR WardNumber = @WardNumber)
    `);


    // --------------------------------------------------
    // PROJECT STATISTICS
    // --------------------------------------------------

    const projectsResult = await request().query(`
      SELECT COUNT(*) AS TotalProjects
      FROM Projects
      WHERE
        (@Municipality = 'all' OR Municipality = @Municipality)
        AND (@WardNumber = 'all' OR WardNumber = @WardNumber)
    `);


    // --------------------------------------------------
    // NOTICE STATISTICS
    // --------------------------------------------------

    const noticesResult = await request().query(`
      SELECT COUNT(*) AS TotalNotices
      FROM Notices
      WHERE Published = 1
        AND (@Municipality = 'all' OR Municipality = @Municipality)
        AND (@WardNumber = 'all' OR WardNumber = @WardNumber)
    `);


    // --------------------------------------------------
    // MUNICIPALITIES
    // --------------------------------------------------

    const municipalitiesResult = await pool.request().query(`
      SELECT MunicipalityID, Name
      FROM Municipalities
      ORDER BY Name
    `);


    // --------------------------------------------------
    // WARDS
    // --------------------------------------------------

    const wardsResult = await pool.request().query(`
      SELECT
        w.WardID,
        w.MunicipalityID,
        m.Name AS Municipality,
        w.WardNumber
      FROM MunicipalityWards w
      INNER JOIN Municipalities m
        ON m.MunicipalityID = w.MunicipalityID
      ORDER BY
        m.Name,
        TRY_CONVERT(INT, w.WardNumber),
        w.WardNumber
    `);


    // --------------------------------------------------
    // RECENT REPORT ACTIVITY
    // --------------------------------------------------

    const activityResult = await request().query(`
      SELECT TOP 8
        r.ReportID,
        r.Title,
        r.Category,
        r.Status,
        r.Municipality,
        r.WardNumber,
        r.CreatedAt,
        r.CitizenID,
        u.FullName AS CitizenName
      FROM Reports r
      LEFT JOIN Users u
        ON u.FirebaseUID = r.CitizenID
      WHERE
        (@Municipality = 'all' OR r.Municipality = @Municipality)
        AND (@WardNumber = 'all' OR r.WardNumber = @WardNumber)
      ORDER BY r.CreatedAt DESC
    `);


    // --------------------------------------------------
    // RESPONSE
    // --------------------------------------------------

    res.json({
      success: true,

      statistics: {
        ...usersResult.recordset[0],
        ...reportsResult.recordset[0],
        ...projectsResult.recordset[0],
        ...noticesResult.recordset[0],
      },

      municipalities: municipalitiesResult.recordset,
      wards: wardsResult.recordset,
      recentActivity: activityResult.recordset,
    });

  } catch (error) {
    console.error('Admin dashboard error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to load admin dashboard data.',
    });
  }
});


// ==================================================
// ADMIN: GET USERS BY ROLE
// GET /api/users/admin/users?role=citizen
// GET /api/users/admin/users?role=worker
// GET /api/users/admin/users?role=officer
// ==================================================

router.get('/admin/users', verifyToken, verifyAdmin, async (req, res) => {
  try {
    const role = String(req.query.role || '').toLowerCase();

    const allowedRoles = ['citizen', 'worker', 'officer'];

    if (!allowedRoles.includes(role)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid user role.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('Role', sql.NVarChar(30), role)
      .query(`
        SELECT
          FirebaseUID,
          FullName,
          Email,
          Phone,
          Role,
          Municipality,
          WardNumber,
          Address,
          Approved,
          CreatedAt
        FROM Users
        WHERE
          (
            (@Role = 'citizen' AND LOWER(Role) = 'citizen')
            OR
            (@Role = 'worker' AND LOWER(Role) IN ('worker', 'field worker'))
            OR
            (@Role = 'officer' AND LOWER(Role) = 'officer')
          )
        ORDER BY CreatedAt DESC
      `);

    res.json({
      success: true,
      users: result.recordset,
    });

  } catch (error) {
    console.error('Admin get users error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to retrieve users.',
    });
  }
});


// ==================================================
// ADMIN: APPROVE OR REVOKE OFFICER APPROVAL
// PATCH /api/users/admin/officers/:firebaseUID/approval
// ==================================================

router.patch(
  '/admin/officers/:firebaseUID/approval',
  verifyToken,
  verifyAdmin,
  async (req, res) => {
    try {
      const { approved } = req.body;
      const firebaseUID = req.params.firebaseUID;

      if (typeof approved !== 'boolean') {
        return res.status(400).json({
          success: false,
          message: 'A valid approval value is required.',
        });
      }

      const pool = await connectDB();

      const result = await pool.request()
        .input('FirebaseUID', sql.NVarChar(128), firebaseUID)
        .input('Approved', sql.Bit, approved)
        .query(`
          UPDATE Users
          SET
            Approved = @Approved,
            UpdatedAt = SYSUTCDATETIME()
          OUTPUT
            INSERTED.FirebaseUID,
            INSERTED.FullName,
            INSERTED.Email,
            INSERTED.Phone,
            INSERTED.Role,
            INSERTED.Municipality,
            INSERTED.WardNumber,
            INSERTED.Approved
          WHERE
            FirebaseUID = @FirebaseUID
            AND LOWER(Role) = 'officer'
        `);

      if (result.recordset.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Officer not found.',
        });
      }

      res.json({
        success: true,
        message: approved
          ? 'Officer approved successfully.'
          : 'Officer approval revoked successfully.',
        officer: result.recordset[0],
      });

    } catch (error) {
      console.error('Admin officer approval error:', error.message);

      res.status(500).json({
        success: false,
        message: 'Unable to update officer approval.',
      });
    }
  }
);


module.exports = router;
