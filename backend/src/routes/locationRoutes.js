
const express = require('express');
const { connectDB, sql } = require('../config/db');

const router = express.Router();

// GET ALL MUNICIPALITIES AND THEIR WARDS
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
        municipality.wards.push(row.WardNumber);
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

module.exports = router;
