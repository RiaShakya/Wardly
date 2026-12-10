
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

  await connectDB();

  const result = await sql.query`
    SELECT FirebaseUID
    FROM Users
    WHERE FirebaseUID = ${uid}
      AND LOWER(Role) = 'admin'
      AND Approved = 1
  `;

  return result.recordset.length > 0;
}

// GET all categories
// Approved Admins and Officers can view categories.
router.get('/', verifyToken, async (req, res) => {
  try {
    const isAdmin = await getApprovedAdmin(req);
    const isOfficer = !isAdmin && await getApprovedOfficer(req);

    if (!isAdmin && !isOfficer) {
      return res.status(403).json({
        success: false,
        message: 'Approved Admin or Officer access required.',
      });
    }

    const result = await sql.query`
      SELECT CategoryID, Name, CreatedAt
      FROM dbo.ProjectCategories
      ORDER BY Name ASC
    `;

    return res.json({
      success: true,
      categories: result.recordset,
    });
  } catch (error) {
    console.error('Get categories error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to load categories.',
    });
  }
});

async function getApprovedOfficer(req) {
  const uid =
    req.user?.uid ||
    req.user?.user_id ||
    req.user?.sub;

  if (!uid) return false;

  await connectDB();

  const result = await sql.query`
    SELECT FirebaseUID
    FROM dbo.Users
    WHERE FirebaseUID = ${uid}
      AND LOWER(Role) = 'officer'
      AND Approved = 1
  `;

  return result.recordset.length > 0;
}

// CREATE category
router.post('/', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const name = String(req.body.name || '').trim();

    if (!name) {
      return res.status(400).json({
        success: false,
        message: 'Category name is required.',
      });
    }

    if (name.length > 100) {
      return res.status(400).json({
        success: false,
        message: 'Category name cannot exceed 100 characters.',
      });
    }

    const existing = await sql.query`
      SELECT CategoryID
      FROM dbo.ProjectCategories
      WHERE LOWER(LTRIM(RTRIM(Name))) = LOWER(${name})
    `;

    if (existing.recordset.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'This category already exists.',
      });
    }

    const result = await sql.query`
      INSERT INTO dbo.ProjectCategories (Name)
      OUTPUT INSERTED.CategoryID, INSERTED.Name, INSERTED.CreatedAt
      VALUES (${name})
    `;

    return res.status(201).json({
      success: true,
      message: 'Category created successfully.',
      category: result.recordset[0],
    });
  } catch (error) {
    console.error('Create category error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to create category.',
    });
  }
});

// UPDATE category
router.put('/:id', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const id = Number(req.params.id);
    const name = String(req.body.name || '').trim();

    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid category ID.',
      });
    }

    if (!name) {
      return res.status(400).json({
        success: false,
        message: 'Category name is required.',
      });
    }

    if (name.length > 100) {
      return res.status(400).json({
        success: false,
        message: 'Category name cannot exceed 100 characters.',
      });
    }

    const duplicate = await sql.query`
      SELECT CategoryID
      FROM dbo.ProjectCategories
      WHERE LOWER(LTRIM(RTRIM(Name))) = LOWER(${name})
        AND CategoryID <> ${id}
    `;

    if (duplicate.recordset.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Another category already uses this name.',
      });
    }

    const result = await sql.query`
      UPDATE dbo.ProjectCategories
      SET Name = ${name}
      OUTPUT INSERTED.CategoryID, INSERTED.Name, INSERTED.CreatedAt
      WHERE CategoryID = ${id}
    `;

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Category not found.',
      });
    }

    return res.json({
      success: true,
      message: 'Category updated successfully.',
      category: result.recordset[0],
    });
  } catch (error) {
    console.error('Update category error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to update category.',
    });
  }
});

// DELETE category
router.delete('/:id', verifyToken, async (req, res) => {
  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid category ID.',
      });
    }

    const categoryResult = await sql.query`
      SELECT Name
      FROM dbo.ProjectCategories
      WHERE CategoryID = ${id}
    `;

    if (categoryResult.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Category not found.',
      });
    }

    const categoryName = categoryResult.recordset[0].Name;

    // Do not delete categories already used by projects or reports.
    const usage = await sql.query`
      SELECT
        (SELECT COUNT(*)
         FROM Projects
         WHERE LOWER(LTRIM(RTRIM(Category))) =
               LOWER(${categoryName})) AS ProjectCount,

        (SELECT COUNT(*)
         FROM Reports
         WHERE LOWER(LTRIM(RTRIM(Category))) =
               LOWER(${categoryName})) AS ReportCount
    `;

    const projectCount = usage.recordset[0].ProjectCount;
    const reportCount = usage.recordset[0].ReportCount;

    if (projectCount > 0 || reportCount > 0) {
      return res.status(409).json({
        success: false,
        message:
          'This category is already being used by projects or reports and cannot be deleted.',
      });
    }

    await sql.query`
      DELETE FROM dbo.ProjectCategories
      WHERE CategoryID = ${id}
    `;

    return res.json({
      success: true,
      message: 'Category deleted successfully.',
    });
  } catch (error) {
    console.error('Delete category error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to delete category.',
    });
  }
});

module.exports = router;
