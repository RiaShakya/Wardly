
const express = require('express');
const router = express.Router();

const { sql, connectDB } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');

// ============================================================
// AUTHENTICATION HELPERS
// ============================================================

function getUID(req) {
  return req.user?.uid || req.user?.user_id || req.user?.sub;
}

// Get an approved officer's municipality and ward from SQL.
// Never trust municipality or ward sent by Flutter.
async function getApprovedOfficer(req) {
  const uid = getUID(req);

  if (!uid) return null;

  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT
        FirebaseUID,
        FullName,
        Municipality,
        WardNumber,
        Role,
        Approved
      FROM dbo.Users
      WHERE FirebaseUID = @uid
        AND LOWER(Role) = 'officer'
        AND Approved = 1
    `);

  if (result.recordset.length === 0) return null;

  const officer = result.recordset[0];

  if (
    !officer.Municipality ||
    !officer.WardNumber
  ) {
    return null;
  }

  return officer;
}

// ============================================================
// ADMIN AUTHENTICATION
// ============================================================

async function getApprovedAdmin(req) {
  const uid = getUID(req);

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

// ============================================================
// PROJECT VALIDATION
// ============================================================

function validateProject(body) {
  const name = body.name?.toString().trim();
  const category = body.category?.toString().trim();
  const location = body.location?.toString().trim();

  if (!name || !category || !location) {
    return 'Project name, category and location are required.';
  }

  const progress = Number(body.progress ?? 0);

  if (
    !Number.isInteger(progress) ||
    progress < 0 ||
    progress > 100
  ) {
    return 'Progress must be a whole number between 0 and 100.';
  }

  const validStatuses = [
    'Planned',
    'In Progress',
    'Completed',
    'On Hold'
  ];

  if (
    body.status &&
    !validStatuses.includes(body.status)
  ) {
    return 'Invalid project status.';
  }

  if (
    body.budget !== null &&
    body.budget !== undefined &&
    body.budget !== '' &&
    (!Number.isFinite(Number(body.budget)) ||
      Number(body.budget) < 0)
  ) {
    return 'Budget must be a valid non-negative number.';
  }

  return null;
}

function parseDate(value) {
  if (!value) return null;

  const date = new Date(value);

  if (Number.isNaN(date.getTime())) {
    return undefined;
  }

  return date;
}

// ============================================================
// ADMIN: GET ALL PROJECTS
// GET /api/projects
// ============================================================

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

// ============================================================
// OFFICER: GET PROJECTS FOR ASSIGNED WARD
// GET /api/projects/officer
// ============================================================

router.get('/officer', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Approved officer profile not found.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input(
        'municipality',
        sql.NVarChar(150),
        officer.Municipality
      )
      .input(
        'wardNumber',
        sql.NVarChar(30),
        officer.WardNumber
      )
      .query(`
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
        WHERE Municipality = @municipality
          AND WardNumber = @wardNumber
        ORDER BY CreatedAt DESC
      `);

    return res.json({
      success: true,
      projects: result.recordset,
      municipality: officer.Municipality,
      wardNumber: officer.WardNumber,
    });
  } catch (error) {
    console.error('Get officer projects error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to retrieve officer projects.',
      error: error.message,
    });
  }
});

// ============================================================
// OFFICER: CREATE PROJECT
// POST /api/projects/officer
// ============================================================

router.post('/officer', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can create projects.',
      });
    }

    const validationError = validateProject(req.body);

    if (validationError) {
      return res.status(400).json({
        success: false,
        message: validationError,
      });
    }

    const startDate = parseDate(req.body.startDate);
    const endDate = parseDate(req.body.endDate);

    if (startDate === undefined || endDate === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Invalid project date.',
      });
    }

    if (startDate && endDate && endDate < startDate) {
      return res.status(400).json({
        success: false,
        message: 'End date cannot be before start date.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('name', sql.NVarChar(200), req.body.name.trim())
      .input('description', sql.NVarChar(sql.MAX), req.body.description || null)
      .input('category', sql.NVarChar(150), req.body.category.trim())
      .input('location', sql.NVarChar(200), req.body.location.trim())
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), officer.WardNumber)
      .input(
        'budget',
        sql.Decimal(18, 2),
        req.body.budget === '' || req.body.budget == null
          ? null
          : Number(req.body.budget)
      )
      .input('progress', sql.Int, Number(req.body.progress ?? 0))
      .input('status', sql.NVarChar(50), req.body.status || 'Planned')
      .input('startDate', sql.DateTime2, startDate)
      .input('endDate', sql.DateTime2, endDate)
      .input('imageURL', sql.NVarChar(1000), req.body.imageURL || null)
      .input('createdBy', sql.NVarChar(128), officer.FirebaseUID)
      .query(`
        INSERT INTO dbo.Projects (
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
          CreatedBy
        )
        OUTPUT INSERTED.*
        VALUES (
          @name,
          @description,
          @category,
          @location,
          @municipality,
          @wardNumber,
          @budget,
          @progress,
          @status,
          @startDate,
          @endDate,
          @imageURL,
          @createdBy
        )
      `);

    return res.status(201).json({
      success: true,
      message: 'Project created successfully.',
      project: result.recordset[0],
    });
  } catch (error) {
    console.error('Create officer project error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to create project.',
      error: error.message,
    });
  }
});

// ============================================================
// OFFICER: UPDATE PROJECT
// PUT /api/projects/officer/:id
// ============================================================

router.put('/officer/:id', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can update projects.',
      });
    }

    const projectId = Number(req.params.id);

    if (!Number.isSafeInteger(projectId) || projectId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid project ID.',
      });
    }

    const validationError = validateProject(req.body);

    if (validationError) {
      return res.status(400).json({
        success: false,
        message: validationError,
      });
    }

    const startDate = parseDate(req.body.startDate);
    const endDate = parseDate(req.body.endDate);

    if (startDate === undefined || endDate === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Invalid project date.',
      });
    }

    if (startDate && endDate && endDate < startDate) {
      return res.status(400).json({
        success: false,
        message: 'End date cannot be before start date.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('projectId', sql.BigInt, projectId)
      .input('name', sql.NVarChar(200), req.body.name.trim())
      .input('description', sql.NVarChar(sql.MAX), req.body.description || null)
      .input('category', sql.NVarChar(150), req.body.category.trim())
      .input('location', sql.NVarChar(200), req.body.location.trim())
      .input(
        'budget',
        sql.Decimal(18, 2),
        req.body.budget === '' || req.body.budget == null
          ? null
          : Number(req.body.budget)
      )
      .input('progress', sql.Int, Number(req.body.progress ?? 0))
      .input('status', sql.NVarChar(50), req.body.status || 'Planned')
      .input('startDate', sql.DateTime2, startDate)
      .input('endDate', sql.DateTime2, endDate)
      .input('imageURL', sql.NVarChar(1000), req.body.imageURL || null)
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), officer.WardNumber)
      .query(`
        UPDATE dbo.Projects
        SET
          Name = @name,
          Description = @description,
          Category = @category,
          Location = @location,
          Budget = @budget,
          Progress = @progress,
          Status = @status,
          StartDate = @startDate,
          EndDate = @endDate,
          ImageURL = @imageURL
        OUTPUT INSERTED.*
        WHERE ProjectID = @projectId
          AND Municipality = @municipality
          AND WardNumber = @wardNumber
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Project not found in your assigned ward.',
      });
    }

    return res.json({
      success: true,
      message: 'Project updated successfully.',
      project: result.recordset[0],
    });
  } catch (error) {
    console.error('Update officer project error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to update project.',
      error: error.message,
    });
  }
});

// ============================================================
// OFFICER: DELETE PROJECT
// DELETE /api/projects/officer/:id
// ============================================================

router.delete('/officer/:id', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can delete projects.',
      });
    }

    const projectId = Number(req.params.id);

    if (!Number.isSafeInteger(projectId) || projectId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid project ID.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('projectId', sql.BigInt, projectId)
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), officer.WardNumber)
      .query(`
        DELETE FROM dbo.Projects
        OUTPUT DELETED.ProjectID
        WHERE ProjectID = @projectId
          AND Municipality = @municipality
          AND WardNumber = @wardNumber
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Project not found in your assigned ward.',
      });
    }

    return res.json({
      success: true,
      message: 'Project deleted successfully.',
    });
  } catch (error) {
    console.error('Delete officer project error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to delete project.',
      error: error.message,
    });
  }
});

module.exports = router;
