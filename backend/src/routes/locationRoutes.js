
const express = require('express');
const { connectDB, sql } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');

const router = express.Router();

// ==================================================
// ADMIN AUTHORIZATION
// ==================================================

async function getApprovedAdmin(req) {
  const uid = req.user?.uid || req.user?.user_id || req.user?.sub;

  if (!uid || req.user?.admin !== true) {
    return false;
  }

  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID
      FROM Users
      WHERE FirebaseUID = @uid
        AND LOWER(Role) = 'admin'
        AND Approved = 1
    `);

  return result.recordset.length > 0;
}

// ==================================================
// VALIDATION
// ==================================================

function validateMunicipality(name, wards) {
  if (!name || typeof name !== 'string' || !name.trim()) {
    return 'Municipality name is required.';
  }

  if (!Array.isArray(wards) || wards.length === 0) {
    return 'At least one ward is required.';
  }

  const normalizedWards = [];

  for (const ward of wards) {
    const number = Number(ward);

    if (!Number.isInteger(number) || number <= 0) {
      return 'Ward numbers must be positive integers.';
    }

    normalizedWards.push(number);
  }

  if (new Set(normalizedWards).size !== normalizedWards.length) {
    return 'Duplicate ward numbers are not allowed.';
  }

  return null;
}

// ==================================================
// GET ALL MUNICIPALITIES AND THEIR WARDS
// ==================================================

router.get('/municipalities', async (req, res) => {
  try {
    const pool = await connectDB();

    const result = await pool.request().query(`
      SELECT
        m.MunicipalityID,
        m.Name,
        w.WardNumber
      FROM Municipalities m
      LEFT JOIN MunicipalityWards w
        ON m.MunicipalityID = w.MunicipalityID
      ORDER BY
        m.Name,
        TRY_CAST(w.WardNumber AS INT),
        w.WardNumber
    `);

    const municipalities = [];

    for (const row of result.recordset) {
      let municipality = municipalities.find(
        item => item.id === row.MunicipalityID.toString()
      );

      if (!municipality) {
        municipality = {
          id: row.MunicipalityID.toString(),
          name: row.Name,
          wards: [],
        };

        municipalities.push(municipality);
      }

      if (row.WardNumber != null) {
        municipality.wards.push(row.WardNumber.toString());
      }
    }

    res.json({
      success: true,
      municipalities,
    });
  } catch (error) {
    console.error('Get municipalities error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to retrieve municipalities.',
    });
  }
});

// ==================================================
// CREATE MUNICIPALITY
// POST /api/locations/municipalities
// ==================================================

router.post('/municipalities', verifyToken, async (req, res) => {
  const { name, wards } = req.body;

  const validationError = validateMunicipality(name, wards);

  if (validationError) {
    return res.status(400).json({
      success: false,
      message: validationError,
    });
  }

  let transaction;

  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const pool = await connectDB();

    const duplicate = await pool.request()
      .input('name', sql.NVarChar(255), name.trim())
      .query(`
        SELECT MunicipalityID
        FROM Municipalities
        WHERE LOWER(Name) = LOWER(@name)
      `);

    if (duplicate.recordset.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'This municipality already exists.',
      });
    }

    transaction = new sql.Transaction(pool);
    await transaction.begin();

    const inserted = await new sql.Request(transaction)
      .input('name', sql.NVarChar(255), name.trim())
      .query(`
        INSERT INTO Municipalities (Name)
        OUTPUT INSERTED.MunicipalityID
        VALUES (@name)
      `);

    const municipalityId = inserted.recordset[0].MunicipalityID;

    for (const ward of wards) {
      await new sql.Request(transaction)
        .input('municipalityId', sql.Int, municipalityId)
        .input('wardNumber', sql.NVarChar(20), String(Number(ward)))
        .query(`
          INSERT INTO MunicipalityWards
            (MunicipalityID, WardNumber)
          VALUES
            (@municipalityId, @wardNumber)
        `);
    }

    await transaction.commit();

    res.status(201).json({
      success: true,
      message: 'Municipality created successfully.',
      municipality: {
        id: municipalityId.toString(),
        name: name.trim(),
        wards: [...new Set(wards.map(w => String(Number(w))))]
          .sort((a, b) => Number(a) - Number(b)),
      },
    });
  } catch (error) {
    if (transaction) {
      try {
        await transaction.rollback();
      } catch (_) {}
    }

    console.error('Create municipality error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to create municipality.',
    });
  }
});

// ==================================================
// UPDATE MUNICIPALITY
// PUT /api/locations/municipalities/:id
// ==================================================

router.put('/municipalities/:id', verifyToken, async (req, res) => {
  const municipalityId = Number(req.params.id);
  const { name, wards } = req.body;

  if (!Number.isInteger(municipalityId) || municipalityId <= 0) {
    return res.status(400).json({
      success: false,
      message: 'Invalid municipality ID.',
    });
  }

  const validationError = validateMunicipality(name, wards);

  if (validationError) {
    return res.status(400).json({
      success: false,
      message: validationError,
    });
  }

  let transaction;

  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const pool = await connectDB();

    const existing = await pool.request()
      .input('id', sql.Int, municipalityId)
      .query(`
        SELECT MunicipalityID, Name
        FROM Municipalities
        WHERE MunicipalityID = @id
      `);

    if (existing.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Municipality not found.',
      });
    }

    const duplicate = await pool.request()
      .input('id', sql.Int, municipalityId)
      .input('name', sql.NVarChar(255), name.trim())
      .query(`
        SELECT MunicipalityID
        FROM Municipalities
        WHERE LOWER(Name) = LOWER(@name)
          AND MunicipalityID <> @id
      `);

    if (duplicate.recordset.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Another municipality already uses this name.',
      });
    }

    transaction = new sql.Transaction(pool);
    await transaction.begin();

    await new sql.Request(transaction)
      .input('id', sql.Int, municipalityId)
      .input('name', sql.NVarChar(255), name.trim())
      .query(`
        UPDATE Municipalities
        SET Name = @name
        WHERE MunicipalityID = @id
      `);

    // Replace this municipality's ward list.
    await new sql.Request(transaction)
      .input('id', sql.Int, municipalityId)
      .query(`
        DELETE FROM MunicipalityWards
        WHERE MunicipalityID = @id
      `);

    for (const ward of wards) {
      await new sql.Request(transaction)
        .input('municipalityId', sql.Int, municipalityId)
        .input('wardNumber', sql.NVarChar(20), String(Number(ward)))
        .query(`
          INSERT INTO MunicipalityWards
            (MunicipalityID, WardNumber)
          VALUES
            (@municipalityId, @wardNumber)
        `);
    }

    await transaction.commit();

    res.json({
      success: true,
      message: 'Municipality updated successfully.',
      municipality: {
        id: municipalityId.toString(),
        name: name.trim(),
        wards: [...new Set(wards.map(w => String(Number(w))))]
          .sort((a, b) => Number(a) - Number(b)),
      },
    });
  } catch (error) {
    if (transaction) {
      try {
        await transaction.rollback();
      } catch (_) {}
    }

    console.error('Update municipality error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to update municipality.',
    });
  }
});

// ==================================================
// DELETE MUNICIPALITY
// DELETE /api/locations/municipalities/:id
// ==================================================

router.delete('/municipalities/:id', verifyToken, async (req, res) => {
  const municipalityId = Number(req.params.id);

  if (!Number.isInteger(municipalityId) || municipalityId <= 0) {
    return res.status(400).json({
      success: false,
      message: 'Invalid municipality ID.',
    });
  }

  let transaction;

  try {
    if (!(await getApprovedAdmin(req))) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const pool = await connectDB();

    const existing = await pool.request()
      .input('id', sql.Int, municipalityId)
      .query(`
        SELECT MunicipalityID, Name
        FROM Municipalities
        WHERE MunicipalityID = @id
      `);

    if (existing.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Municipality not found.',
      });
    }

    const municipalityName = existing.recordset[0].Name;

    // Do not delete a municipality referenced by existing records.
    const references = await pool.request()
      .input('name', sql.NVarChar(255), municipalityName)
      .query(`
        SELECT
          CASE WHEN EXISTS (
            SELECT 1 FROM Users WHERE Municipality = @name
          ) THEN 1 ELSE 0 END AS HasUsers,

          CASE WHEN EXISTS (
            SELECT 1 FROM Reports WHERE Municipality = @name
          ) THEN 1 ELSE 0 END AS HasReports,

          CASE WHEN EXISTS (
            SELECT 1 FROM Projects WHERE Municipality = @name
          ) THEN 1 ELSE 0 END AS HasProjects,

          CASE WHEN EXISTS (
            SELECT 1 FROM Notices WHERE Municipality = @name
          ) THEN 1 ELSE 0 END AS HasNotices
      `);

    const usage = references.recordset[0];

    if (
      usage.HasUsers ||
      usage.HasReports ||
      usage.HasProjects ||
      usage.HasNotices
    ) {
      return res.status(409).json({
        success: false,
        message:
          'This municipality is linked to existing users, reports, projects, or notices. It cannot be deleted.',
      });
    }

    transaction = new sql.Transaction(pool);
    await transaction.begin();

    await new sql.Request(transaction)
      .input('id', sql.Int, municipalityId)
      .query(`
        DELETE FROM MunicipalityWards
        WHERE MunicipalityID = @id
      `);

    await new sql.Request(transaction)
      .input('id', sql.Int, municipalityId)
      .query(`
        DELETE FROM Municipalities
        WHERE MunicipalityID = @id
      `);

    await transaction.commit();

    res.json({
      success: true,
      message: 'Municipality deleted successfully.',
    });
  } catch (error) {
    if (transaction) {
      try {
        await transaction.rollback();
      } catch (_) {}
    }

    console.error('Delete municipality error:', error.message);

    res.status(500).json({
      success: false,
      message: 'Unable to delete municipality.',
    });
  }
});

module.exports = router;
