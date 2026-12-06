
const express = require('express');
const { connectDB, sql } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');
const { createNotification } = require('../services/notificationService');

const router = express.Router();

// Check that the logged-in user is an approved Officer.
async function getApprovedOfficer(uid) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID, Role, Municipality, WardNumber, Approved
      FROM Users
      WHERE FirebaseUID = @uid
    `);

  if (result.recordset.length === 0) {
    return null;
  }

  const officer = result.recordset[0];

  if (
    String(officer.Role).toLowerCase() !== 'officer' ||
    officer.Approved !== true
  ) {
    return null;
  }

  return officer;
}

// Check that a report belongs to the Officer's municipality and ward.
function isReportInOfficerWard(report, officer) {
  return (
    String(report.Municipality).toLowerCase() ===
      String(officer.Municipality).toLowerCase() &&
    String(report.WardNumber) === String(officer.WardNumber)
  );
}

// --------------------------------------------------
// CITIZEN: SUBMIT A REPORT
// POST /api/reports
// --------------------------------------------------

router.post('/', verifyToken, async (req, res) => {
  try {
    const {
      title,
      category,
      description,
      location,
      municipality,
      wardNumber,
      imageUrl,
    } = req.body;

    if (
      !title ||
      !category ||
      !location ||
      !municipality ||
      !wardNumber
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please provide all required report details.',
      });
    }

    const pool = await connectDB();

    const userResult = await pool.request()
      .input('uid', sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT FirebaseUID, Role, Municipality, WardNumber
        FROM Users
        WHERE FirebaseUID = @uid
      `);

    if (userResult.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Citizen profile was not found.',
      });
    }

    const user = userResult.recordset[0];

    if (String(user.Role).toLowerCase() !== 'citizen') {
      return res.status(403).json({
        success: false,
        message: 'Only citizens can submit reports.',
      });
    }

    if (
      String(user.Municipality).toLowerCase() !==
        municipality.trim().toLowerCase() ||
      String(user.WardNumber) !== String(wardNumber)
    ) {
      return res.status(403).json({
        success: false,
        message: 'You can only submit reports for your registered ward.',
      });
    }

    const result = await pool.request()
      .input('citizenId', sql.NVarChar(128), req.user.uid)
      .input('title', sql.NVarChar(200), title.trim())
      .input('category', sql.NVarChar(100), category.trim())
      .input('description', sql.NVarChar(sql.MAX), description || '')
      .input('location', sql.NVarChar(sql.MAX), location.trim())
      .input('municipality', sql.NVarChar(150), municipality.trim())
      .input('wardNumber', sql.NVarChar(30), String(wardNumber))
      .input('imageUrl', sql.NVarChar(sql.MAX), imageUrl || null)
      .query(`
        INSERT INTO Reports (
          CitizenID, Title, Category, Description, Location,
          ImageURL, Municipality, WardNumber, Status
        )
        OUTPUT INSERTED.*
        VALUES (
          @citizenId, @title, @category, @description, @location,
          @imageUrl, @municipality, @wardNumber, 'Pending'
        )
      `);

   // Send confirmation notification to the citizen.
await createNotification({
  recipientId: req.user.uid,
  title: 'Report Submitted Successfully',
  message: `Your report "${title.trim()}" has been submitted and is awaiting review.`,
  type: 'REPORT_SUBMITTED',
  relatedId: result.recordset[0].ReportID,
});

return res.status(201).json({
  success: true,
  message: 'Report submitted successfully.',
  report: result.recordset[0],
});
  } catch (error) {
    console.error('Create report error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to submit your report.',
    });
  }
});

// --------------------------------------------------
// CITIZEN: GET THEIR OWN REPORTS
// GET /api/reports/my
// --------------------------------------------------

router.get('/my', verifyToken, async (req, res) => {
  try {
    const pool = await connectDB();

    const result = await pool.request()
      .input('citizenId', sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT *
        FROM Reports
        WHERE CitizenID = @citizenId
        ORDER BY CreatedAt DESC
      `);

    return res.json({
      success: true,
      reports: result.recordset,
    });
  } catch (error) {
    console.error('Get citizen reports error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve your reports.',
    });
  }
});

// --------------------------------------------------
// OFFICER: GET REPORTS FOR THEIR OWN WARD
// GET /api/reports/officer
// --------------------------------------------------

router.get('/officer', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'An approved Officer account is required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), String(officer.WardNumber))
      .query(`
        SELECT *
        FROM Reports
        WHERE Municipality = @municipality
          AND WardNumber = @wardNumber
        ORDER BY CreatedAt DESC
      `);

    return res.json({
      success: true,
      reports: result.recordset,
    });
  } catch (error) {
    console.error('Get Officer reports error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve ward reports.',
    });
  }
});

// --------------------------------------------------
// OFFICER: GET ONE REPORT
// GET /api/reports/:id
// --------------------------------------------------

router.get('/:id', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'An approved Officer account is required.',
      });
    }

    const reportId = Number(req.params.id);

    if (!Number.isInteger(reportId) || reportId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('reportId', sql.BigInt, reportId)
      .query(`
        SELECT *
        FROM Reports
        WHERE ReportID = @reportId
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Report not found.',
      });
    }

    const report = result.recordset[0];

    if (!isReportInOfficerWard(report, officer)) {
      return res.status(403).json({
        success: false,
        message: 'You cannot access reports outside your ward.',
      });
    }

    return res.json({
      success: true,
      report,
    });
  } catch (error) {
    console.error('Get report details error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve report details.',
    });
  }
});

// --------------------------------------------------
// OFFICER: UPDATE REPORT STATUS AND REMARKS
// PUT /api/reports/:id/status
// --------------------------------------------------

router.put('/:id/status', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'An approved Officer account is required.',
      });
    }

    const reportId = Number(req.params.id);
    const { status, officerRemarks } = req.body;

    if (!Number.isInteger(reportId) || reportId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report ID.',
      });
    }

    const allowedStatuses = ['Pending', 'In Progress', 'Resolved'];

    if (!allowedStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid report status.',
      });
    }

    const pool = await connectDB();

    const reportResult = await pool.request()
      .input('reportId', sql.BigInt, reportId)
      .query(`
        SELECT *
        FROM Reports
        WHERE ReportID = @reportId
      `);

    if (reportResult.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Report not found.',
      });
    }

    const report = reportResult.recordset[0];

    if (!isReportInOfficerWard(report, officer)) {
      return res.status(403).json({
        success: false,
        message: 'You cannot update reports outside your ward.',
      });
    }

    // A report can only be resolved after its assigned Worker
    // has completed the related task.
    if (status === 'Resolved') {
      const taskResult = await pool.request()
        .input('reportId', sql.BigInt, reportId)
        .query(`
          SELECT TOP 1 TaskID
          FROM WorkerTasks
          WHERE ReportID = @reportId
            AND LOWER(Status) IN ('completed', 'task completed')
          ORDER BY CompletedAt DESC
        `);

      if (taskResult.recordset.length === 0) {
        return res.status(400).json({
          success: false,
          message:
            'This report cannot be resolved until its Worker task is completed.',
        });
      }
    }

    const updateResult = await pool.request()
      .input('reportId', sql.BigInt, reportId)
      .input('officerId', sql.NVarChar(128), req.user.uid)
      .input('status', sql.NVarChar(40), status)
      .input(
        'officerRemarks',
        sql.NVarChar(sql.MAX),
        officerRemarks ?? ''
      )
      .query(`
        UPDATE Reports
        SET
          Status = @status,
          OfficerRemarks = @officerRemarks,
          AssignedOfficerID = @officerId,
          UpdatedAt = SYSUTCDATETIME()
        OUTPUT INSERTED.*
        WHERE ReportID = @reportId
      `);

// Notify the citizen only when the report status actually changes.
if (String(report.Status) !== String(status)) {
  let notificationTitle = 'Report Status Updated';
  let notificationMessage = `Your report "${report.Title}" is now ${status}.`;

  if (status === 'In Progress') {
    notificationTitle = 'Work Has Started';
    notificationMessage =
      `Work on your report "${report.Title}" is now in progress.`;
  }

  if (status === 'Resolved') {
    notificationTitle = 'Report Resolved';
    notificationMessage =
      `Your report "${report.Title}" has been resolved.`;
  }

  await createNotification({
    recipientId: report.CitizenID,
    title: notificationTitle,
    message: notificationMessage,
    type: 'REPORT_STATUS_UPDATED',
    relatedId: reportId,
  });
}

return res.json({
  success: true,
  message: 'Report updated successfully.',
  report: updateResult.recordset[0],
});
  } catch (error) {
    console.error('Update report error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to update the report.',
    });
  }
});

module.exports = router;
