
const express = require('express');
const { connectDB, sql } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');
const { createNotification } = require('../services/notificationService');

const router = express.Router();

function getUid(req) {
  return req.user?.uid || req.user?.user_id || req.user?.sub;
}

function isApproved(value) {
  return Number(value) === 1;
}

async function getApprovedOfficer(uid) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID, FullName, Role, Municipality, WardNumber, Approved
      FROM Users
      WHERE FirebaseUID = @uid
    `);

  if (result.recordset.length === 0) return null;

  const officer = result.recordset[0];

  if (
    String(officer.Role).toLowerCase() !== 'officer' ||
    !isApproved(officer.Approved)
  ) {
    return null;
  }

  return officer;
}

function isReportInOfficerWard(report, officer) {
  return (
    String(report.Municipality).trim().toLowerCase() ===
      String(officer.Municipality).trim().toLowerCase() &&
    String(report.WardNumber) === String(officer.WardNumber)
  );
}

async function notifySafely(notification) {
  try {
    await createNotification(notification);
  } catch (error) {
    console.error('Notification error:', error.message);
  }
}

// Returns the latest assigned worker with each report.
const reportWithWorkerSql = `
  SELECT
    r.*,
    assignedWorker.WorkerID AS AssignedWorkerID,
    assignedWorker.AssignedWorkerName,
    assignedWorker.AssignedWorkerEmail
  FROM Reports r
  OUTER APPLY (
    SELECT TOP 1
      wt.WorkerID,
      worker.FullName AS AssignedWorkerName,
      worker.Email AS AssignedWorkerEmail
    FROM WorkerTasks wt
    LEFT JOIN Users worker
      ON worker.FirebaseUID = wt.WorkerID
    WHERE wt.ReportID = r.ReportID
    ORDER BY wt.AssignedAt DESC, wt.TaskID DESC
  ) assignedWorker
`;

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
      .input('uid', sql.NVarChar(128), getUid(req))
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
      String(user.Municipality).trim().toLowerCase() !==
        municipality.trim().toLowerCase() ||
      String(user.WardNumber) !== String(wardNumber)
    ) {
      return res.status(403).json({
        success: false,
        message: 'You can only submit reports for your registered ward.',
      });
    }

    const result = await pool.request()
      .input('citizenId', sql.NVarChar(128), getUid(req))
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

    const newReport = result.recordset[0];

    await notifySafely({
      recipientId: getUid(req),
      title: 'Report Submitted Successfully',
      message: `Your report "${title.trim()}" has been submitted and is awaiting review.`,
      type: 'REPORT_SUBMITTED',
      relatedId: newReport.ReportID,
    });

    return res.status(201).json({
      success: true,
      message: 'Report submitted successfully.',
      report: newReport,
    });
  } catch (error) {
    console.error('Create report error:', error);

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
      .input('citizenId', sql.NVarChar(128), getUid(req))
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
    console.error('Get citizen reports error:', error);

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
    const officer = await getApprovedOfficer(getUid(req));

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
        ${reportWithWorkerSql}
        WHERE r.Municipality = @municipality
          AND r.WardNumber = @wardNumber
        ORDER BY r.CreatedAt DESC
      `);

    return res.json({
      success: true,
      reports: result.recordset,
    });
  } catch (error) {
    console.error('Get Officer reports error:', error);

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
    const officer = await getApprovedOfficer(getUid(req));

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
        ${reportWithWorkerSql}
        WHERE r.ReportID = @reportId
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
    console.error('Get report details error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve report details.',
    });
  }
});

// --------------------------------------------------
// OFFICER: SAVE STATUS, REMARKS AND WORKER TOGETHER
// PUT /api/reports/:id/status
// --------------------------------------------------

router.put('/:id/status', verifyToken, async (req, res) => {
  let transaction;
  let transactionStarted = false;

  try {
    const officer = await getApprovedOfficer(getUid(req));

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'An approved Officer account is required.',
      });
    }

    const reportId = Number(req.params.id);
    const { status, officerRemarks, workerId } = req.body;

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

    const selectedWorkerId =
      workerId == null || String(workerId).trim() === ''
        ? null
        : String(workerId).trim();

    // Assigning a worker means the report is in progress.
    const finalStatus = selectedWorkerId ? 'In Progress' : status;

    const pool = await connectDB();

    transaction = new sql.Transaction(pool);
    await transaction.begin();
    transactionStarted = true;

    // Lock the report while the changes are being saved.
    const reportResult = await new sql.Request(transaction)
      .input('reportId', sql.BigInt, reportId)
      .query(`
        SELECT *
        FROM Reports WITH (UPDLOCK, HOLDLOCK)
        WHERE ReportID = @reportId
      `);

    if (reportResult.recordset.length === 0) {
      await transaction.rollback();
      transactionStarted = false;

      return res.status(404).json({
        success: false,
        message: 'Report not found.',
      });
    }

    const report = reportResult.recordset[0];

    if (!isReportInOfficerWard(report, officer)) {
      await transaction.rollback();
      transactionStarted = false;

      return res.status(403).json({
        success: false,
        message: 'You cannot update reports outside your ward.',
      });
    }

    if (
      String(report.Status).toLowerCase() === 'resolved' ||
      String(report.Status).toLowerCase() === 'rejected'
    ) {
      await transaction.rollback();
      transactionStarted = false;

      return res.status(400).json({
        success: false,
        message: 'Report is already closed.',
      });
    }

    let newlyAssigned = false;

    // Validate and assign the selected worker within this transaction.
    if (selectedWorkerId) {
      const workerResult = await new sql.Request(transaction)
        .input('workerId', sql.NVarChar(128), selectedWorkerId)
        .query(`
          SELECT FirebaseUID, FullName, Email, Role,
                 Municipality, WardNumber, Approved
          FROM Users
          WHERE FirebaseUID = @workerId
        `);

      if (workerResult.recordset.length === 0) {
        await transaction.rollback();
        transactionStarted = false;

        return res.status(404).json({
          success: false,
          message: 'Selected worker was not found.',
        });
      }

      const worker = workerResult.recordset[0];

      if (
        String(worker.Role).toLowerCase() !== 'worker' ||
        !isApproved(worker.Approved)
      ) {
        await transaction.rollback();
        transactionStarted = false;

        return res.status(403).json({
          success: false,
          message: 'Selected worker is not an approved worker.',
        });
      }

      if (
        String(worker.Municipality).trim().toLowerCase() !==
          String(officer.Municipality).trim().toLowerCase() ||
        String(worker.WardNumber) !== String(officer.WardNumber)
      ) {
        await transaction.rollback();
        transactionStarted = false;

        return res.status(403).json({
          success: false,
          message: 'You can only assign workers from your own ward.',
        });
      }

      // Check the latest task for this report.
      const latestTaskResult = await new sql.Request(transaction)
        .input('reportId', sql.BigInt, reportId)
        .query(`
          SELECT TOP 1 TaskID, WorkerID, Status
          FROM WorkerTasks WITH (UPDLOCK, HOLDLOCK)
          WHERE ReportID = @reportId
          ORDER BY AssignedAt DESC, TaskID DESC
        `);

      const latestTask = latestTaskResult.recordset[0];

      const activeTaskResult = await new sql.Request(transaction)
        .input('reportId', sql.BigInt, reportId)
        .query(`
          SELECT TOP 1 TaskID, WorkerID
          FROM WorkerTasks WITH (UPDLOCK, HOLDLOCK)
          WHERE ReportID = @reportId
            AND LOWER(Status) IN ('assigned', 'in progress')
          ORDER BY AssignedAt DESC, TaskID DESC
        `);

      const activeTask = activeTaskResult.recordset[0];

      if (
        activeTask &&
        String(activeTask.WorkerID) !== selectedWorkerId
      ) {
        await transaction.rollback();
        transactionStarted = false;

        return res.status(409).json({
          success: false,
          message:
            'This report already has an active task assigned to another worker.',
        });
      }

      // Do not create a duplicate task if the same worker is already
      // assigned, including when their previous task is completed.
      const sameWorkerAlreadyLatest =
        latestTask &&
        String(latestTask.WorkerID) === selectedWorkerId;

      if (!activeTask && !sameWorkerAlreadyLatest) {
        await new sql.Request(transaction)
          .input('reportId', sql.BigInt, reportId)
          .input('workerId', sql.NVarChar(128), selectedWorkerId)
          .input('officerId', sql.NVarChar(128), getUid(req))
          .input('title', sql.NVarChar(200), report.Title)
          .input('description', sql.NVarChar(sql.MAX), report.Description || '')
          .input('location', sql.NVarChar(sql.MAX), report.Location || '')
          .query(`
            INSERT INTO WorkerTasks (
              ReportID,
              WorkerID,
              AssignedBy,
              Title,
              Description,
              Location,
              Status,
              AssignedAt
            )
            VALUES (
              @reportId,
              @workerId,
              @officerId,
              @title,
              @description,
              @location,
              'Assigned',
              SYSUTCDATETIME()
            )
          `);

        newlyAssigned = true;
      }
    }

    // A report can only be resolved after a worker task is completed.
    if (finalStatus === 'Resolved') {
      const taskResult = await new sql.Request(transaction)
        .input('reportId', sql.BigInt, reportId)
        .query(`
          SELECT TOP 1 TaskID
          FROM WorkerTasks
          WHERE ReportID = @reportId
            AND LOWER(Status) IN ('completed', 'task completed')
          ORDER BY CompletedAt DESC, TaskID DESC
        `);

      if (taskResult.recordset.length === 0) {
        await transaction.rollback();
        transactionStarted = false;

        return res.status(400).json({
          success: false,
          message:
            'This report cannot be resolved until its worker task is completed.',
        });
      }
    }

    const updateResult = await new sql.Request(transaction)
      .input('reportId', sql.BigInt, reportId)
      .input('officerId', sql.NVarChar(128), getUid(req))
      .input('status', sql.NVarChar(40), finalStatus)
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
        WHERE ReportID = @reportId
      `);

    await transaction.commit();
    transactionStarted = false;

    // Notifications are sent after the database transaction commits.
    // A notification failure will not undo the saved report changes.
    if (newlyAssigned && selectedWorkerId) {
      await notifySafely({
        recipientId: selectedWorkerId,
        title: 'New Task Assigned',
        message: `You have been assigned to report "${report.Title}".`,
        type: 'WORKER_TASK_ASSIGNED',
        relatedId: reportId,
      });
    }

    if (String(report.Status) !== String(finalStatus)) {
      let notificationTitle = 'Report Status Updated';
      let notificationMessage =
        `Your report "${report.Title}" is now ${finalStatus}.`;

      if (finalStatus === 'In Progress') {
        notificationTitle = 'Work Has Started';
        notificationMessage =
          `Work on your report "${report.Title}" is now in progress.`;
      }

      if (finalStatus === 'Resolved') {
        notificationTitle = 'Report Resolved';
        notificationMessage =
          `Your report "${report.Title}" has been resolved.`;
      }

      await notifySafely({
        recipientId: report.CitizenID,
        title: notificationTitle,
        message: notificationMessage,
        type: 'REPORT_STATUS_UPDATED',
        relatedId: reportId,
      });
    }

    // Return the updated report together with its latest worker details.
    const updatedResult = await pool.request()
      .input('reportId', sql.BigInt, reportId)
      .query(`
        ${reportWithWorkerSql}
        WHERE r.ReportID = @reportId
      `);

    return res.json({
      success: true,
      message: 'Report changes saved successfully.',
      report: updatedResult.recordset[0],
    });
  } catch (error) {
    if (transactionStarted && transaction) {
      try {
        await transaction.rollback();
      } catch (rollbackError) {
        console.error('Transaction rollback error:', rollbackError.message);
      }
    }

    console.error('Save report changes error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to save report changes.',
    });
  }
});

module.exports = router;
