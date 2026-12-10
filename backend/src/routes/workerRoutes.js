
const express = require('express');
const { connectDB, sql } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');
const { createNotification } = require('../services/notificationService');
const { auth } = require('../config/firebaseAdmin');

const router = express.Router();

// ==================================================
// COMMON HELPERS
// ==================================================

function getUserId(req) {
  return req.user?.uid || req.user?.user_id || req.user?.sub;
}

function isApproved(value) {
  return Number(value) === 1;
}

function sameWard(first, second) {
  return (
    String(first?.Municipality || '').trim().toLowerCase() ===
      String(second?.Municipality || '').trim().toLowerCase() &&
    String(first?.WardNumber || '').trim() ===
      String(second?.WardNumber || '').trim()
  );
}

async function sendNotification(notification) {
  try {
    if (!notification.recipientId) return;
    await createNotification(notification);
  } catch (error) {
    console.error('Notification error:', error.message);
  }
}

// ==================================================
// CHECK APPROVED ADMIN
// ==================================================

async function getApprovedAdmin(req) {
  const uid = getUserId(req);

  if (!uid || req.user?.admin !== true) {
    return null;
  }

  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID, Role, Approved
      FROM Users
      WHERE FirebaseUID = @uid
    `);

  if (result.recordset.length === 0) return null;

  const admin = result.recordset[0];

  if (
    String(admin.Role || '').toLowerCase() !== 'admin' ||
    !isApproved(admin.Approved)
  ) {
    return null;
  }

  return admin;
}

// ==================================================
// CHECK APPROVED OFFICER
// ==================================================

async function getApprovedOfficer(uid) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT
        FirebaseUID,
        FullName,
        Email,
        Phone,
        Role,
        Municipality,
        WardNumber,
        Approved
      FROM Users
      WHERE FirebaseUID = @uid
    `);

  if (result.recordset.length === 0) return null;

  const officer = result.recordset[0];

  if (
    String(officer.Role || '').toLowerCase() !== 'officer' ||
    !isApproved(officer.Approved)
  ) {
    return null;
  }

  return officer;
}

// ==================================================
// CHECK APPROVED WORKER
// ==================================================

async function getWorker(uid) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT
        FirebaseUID,
        FullName,
        Email,
        Phone,
        Role,
        Municipality,
        WardNumber,
        Approved
      FROM Users
      WHERE FirebaseUID = @uid
    `);

  if (result.recordset.length === 0) return null;

  const worker = result.recordset[0];

  if (
    String(worker.Role).toLowerCase() !== 'worker' ||
    !isApproved(worker.Approved)
  ) {
    return null;
  }

  return worker;
}

// ==================================================
// OFFICER: ASSIGN REPORT TO WORKER
// POST /api/workers/assign
// ==================================================

router.post('/assign', verifyToken, async (req, res) => {
  let transaction;
  let transactionStarted = false;

  try {
    const officerId = getUserId(req);

    if (!officerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    const officer = await getApprovedOfficer(officerId);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'An approved Officer account is required.',
      });
    }

    const { reportId, workerId } = req.body;
    const id = Number(reportId);

    if (
      !Number.isSafeInteger(id) ||
      id <= 0 ||
      typeof workerId !== 'string' ||
      !workerId.trim()
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a valid report ID and Worker ID.',
      });
    }

    const worker = await getWorker(workerId.trim());

    if (!worker) {
      return res.status(404).json({
        success: false,
        message: 'Approved Worker account not found.',
      });
    }

    if (!sameWard(worker, officer)) {
      return res.status(403).json({
        success: false,
        message: 'You can only assign tasks to Workers in your ward.',
      });
    }

    const pool = await connectDB();

    transaction = new sql.Transaction(pool);
    await transaction.begin();
    transactionStarted = true;

    const reportResult = await new sql.Request(transaction)
      .input('reportId', sql.BigInt, id)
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

    if (!sameWard(report, officer)) {
      await transaction.rollback();
      transactionStarted = false;

      return res.status(403).json({
        success: false,
        message: 'You cannot assign reports outside your ward.',
      });
    }

    if (
      ['resolved', 'rejected'].includes(
        String(report.Status || '').toLowerCase()
      )
    ) {
      await transaction.rollback();
      transactionStarted = false;

      return res.status(400).json({
        success: false,
        message: 'This report cannot be assigned.',
      });
    }

    const existingTask = await new sql.Request(transaction)
      .input('reportId', sql.BigInt, id)
      .query(`
        SELECT TOP 1 TaskID
        FROM WorkerTasks WITH (UPDLOCK, HOLDLOCK)
        WHERE ReportID = @reportId
          AND LOWER(Status) IN ('assigned', 'in progress')
      `);

    if (existingTask.recordset.length > 0) {
      await transaction.rollback();
      transactionStarted = false;

      return res.status(400).json({
        success: false,
        message: 'This report already has an active Worker task.',
      });
    }

    const taskResult = await new sql.Request(transaction)
      .input('reportId', sql.BigInt, id)
      .input('workerId', sql.NVarChar(128), worker.FirebaseUID)
      .input('officerId', sql.NVarChar(128), officerId)
      .input('title', sql.NVarChar(400), report.Title || 'Assigned Report')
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
        OUTPUT INSERTED.*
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

    await new sql.Request(transaction)
      .input('reportId', sql.BigInt, id)
      .input('officerId', sql.NVarChar(128), officerId)
      .query(`
        UPDATE Reports
        SET
          Status = 'In Progress',
          AssignedOfficerID = @officerId,
          UpdatedAt = SYSUTCDATETIME()
        WHERE ReportID = @reportId
      `);

    await transaction.commit();
    transactionStarted = false;

    const task = taskResult.recordset[0];

    await sendNotification({
      recipientId: worker.FirebaseUID,
      title: 'New Task Assigned',
      message: `You have been assigned a new task: "${report.Title}".`,
      type: 'TASK_ASSIGNED',
      relatedId: id,
    });

    if (String(report.Status).toLowerCase() !== 'in progress') {
      await sendNotification({
        recipientId: report.CitizenID,
        title: 'Work Has Started',
        message: `A Worker has been assigned to your report "${report.Title}". Work is now in progress.`,
        type: 'REPORT_STATUS_UPDATED',
        relatedId: id,
      });
    }

    return res.status(201).json({
      success: true,
      message: 'Task assigned successfully.',
      task,
    });

  } catch (error) {
    if (transactionStarted && transaction) {
      try {
        await transaction.rollback();
      } catch (rollbackError) {
        console.error('Assignment rollback error:', rollbackError.message);
      }
    }

    console.error('Assign Worker task error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to assign the Worker task.',
    });
  }
});

// ==================================================
// WORKER: GET MY ASSIGNED TASKS
// GET /api/workers/my-tasks
// ==================================================

router.get('/my-tasks', verifyToken, async (req, res) => {
  try {
    const workerId = getUserId(req);

    if (!workerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    const worker = await getWorker(workerId);

    if (!worker) {
      return res.status(403).json({
        success: false,
        message: 'An approved Worker account is required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('workerId', sql.NVarChar(128), workerId)
      .query(`
        SELECT
          t.*,
          r.Status AS ReportStatus,
          r.Category AS ReportCategory,
          r.CitizenID
        FROM WorkerTasks t
        LEFT JOIN Reports r
          ON t.ReportID = r.ReportID
        WHERE t.WorkerID = @workerId
        ORDER BY t.AssignedAt DESC
      `);

    return res.status(200).json({
      success: true,
      tasks: result.recordset,
    });

  } catch (error) {
    console.error('Get Worker tasks error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve Worker tasks.',
    });
  }
});

// ==================================================
// WORKER: GET ONE TASK
// GET /api/workers/task/:id
// ==================================================

router.get('/task/:id', verifyToken, async (req, res) => {
  try {
    const workerId = getUserId(req);

    if (!workerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    const worker = await getWorker(workerId);

    if (!worker) {
      return res.status(403).json({
        success: false,
        message: 'An approved Worker account is required.',
      });
    }

    const taskId = Number(req.params.id);

    if (!Number.isSafeInteger(taskId) || taskId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task ID.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('taskId', sql.BigInt, taskId)
      .input('workerId', sql.NVarChar(128), workerId)
      .query(`
        SELECT
          t.*,
          r.Status AS ReportStatus,
          r.Category AS ReportCategory,
          r.CitizenID
        FROM WorkerTasks t
        LEFT JOIN Reports r
          ON t.ReportID = r.ReportID
        WHERE t.TaskID = @taskId
          AND t.WorkerID = @workerId
      `);

    if (result.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Task not found.',
      });
    }

    return res.status(200).json({
      success: true,
      task: result.recordset[0],
    });

  } catch (error) {
    console.error('Get Worker task error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve task details.',
    });
  }
});

// ==================================================
// WORKER: UPDATE TASK STATUS
// PUT /api/workers/task/:id/status
// ==================================================

router.put('/task/:id/status', verifyToken, async (req, res) => {
  try {
    const workerId = getUserId(req);

    if (!workerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    const worker = await getWorker(workerId);

    if (!worker) {
      return res.status(403).json({
        success: false,
        message: 'An approved Worker account is required.',
      });
    }

    const taskId = Number(req.params.id);

    const {
      status,
      completionNotes,
      completionImageUrl,
    } = req.body;

    if (!Number.isSafeInteger(taskId) || taskId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task ID.',
      });
    }

    // Accept Flutter's "Completed" value and the database's
    // "Completed - Awaiting Verification" value.
    const incomingStatus = String(status || '').trim().toLowerCase();

    let databaseStatus;

    if (incomingStatus === 'in progress') {
      databaseStatus = 'In Progress';
    } else if (
      incomingStatus === 'completed' ||
      incomingStatus === 'completed - awaiting verification'
    ) {
      databaseStatus = 'Completed - Awaiting Verification';
    } else {
      return res.status(400).json({
        success: false,
        message: 'Invalid task status.',
      });
    }

    const isCompleting =
      databaseStatus === 'Completed - Awaiting Verification';

    if (
      isCompleting &&
      !String(completionNotes || '').trim() &&
      !String(completionImageUrl || '').trim()
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please provide completion notes or an image URL.',
      });
    }

    const pool = await connectDB();

    const taskResult = await pool.request()
      .input('taskId', sql.BigInt, taskId)
      .input('workerId', sql.NVarChar(128), workerId)
      .query(`
        SELECT
          t.*,
          r.CitizenID,
          r.Title AS ReportTitle
        FROM WorkerTasks t
        LEFT JOIN Reports r
          ON t.ReportID = r.ReportID
        WHERE t.TaskID = @taskId
          AND t.WorkerID = @workerId
      `);

    if (taskResult.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Task not found or not assigned to you.',
      });
    }

    const task = taskResult.recordset[0];
    const currentTaskStatus = String(task.Status || '').trim().toLowerCase();

    if (
      currentTaskStatus === 'completed' ||
      currentTaskStatus === 'completed - awaiting verification' ||
      currentTaskStatus === 'verified'
    ) {
      return res.status(400).json({
        success: false,
        message: 'This task has already been completed or verified.',
      });
    }

    if (
      !['assigned', 'in progress'].includes(currentTaskStatus)
    ) {
      return res.status(400).json({
        success: false,
        message: 'This task cannot be updated.',
      });
    }

    const updateResult = await pool.request()
      .input('taskId', sql.BigInt, taskId)
      .input('workerId', sql.NVarChar(128), workerId)
      .input('status', sql.NVarChar(60), databaseStatus)
      .input(
        'completionNotes',
        sql.NVarChar(sql.MAX),
        completionNotes || ''
      )
      .input(
        'completionImageUrl',
        sql.NVarChar(sql.MAX),
        completionImageUrl || null
      )
      .query(`
        UPDATE WorkerTasks
        SET
          Status = @status,
          CompletionNotes = @completionNotes,
          CompletionImageURL = @completionImageUrl,
          CompletedAt = CASE
            WHEN @status = 'Completed - Awaiting Verification'
              THEN SYSUTCDATETIME()
            ELSE NULL
          END
        OUTPUT INSERTED.*
        WHERE TaskID = @taskId
          AND WorkerID = @workerId
      `);

    if (updateResult.recordset.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Unable to update this task.',
      });
    }

    // Notify Citizen when work starts.
    if (
      databaseStatus === 'In Progress' &&
      currentTaskStatus !== 'in progress'
    ) {
      await sendNotification({
        recipientId: task.CitizenID,
        title: 'Work Has Started',
        message: `Work on your report "${task.ReportTitle || task.Title}" has started.`,
        type: 'REPORT_STATUS_UPDATED',
        relatedId: task.ReportID,
      });
    }

    // Notify Officer and Citizen when Worker completes the task.
    if (isCompleting) {
      if (task.AssignedBy) {
        await sendNotification({
          recipientId: task.AssignedBy,
          title: 'Worker Task Completed',
          message: `The Worker has completed the task "${task.Title}". Please verify the work.`,
          type: 'TASK_COMPLETED',
          relatedId: task.ReportID,
        });
      }

      await sendNotification({
        recipientId: task.CitizenID,
        title: 'Work Completed - Awaiting Verification',
        message: `Work on your report "${task.ReportTitle || task.Title}" has been completed and is awaiting Officer verification.`,
        type: 'TASK_COMPLETED',
        relatedId: task.ReportID,
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Task updated successfully.',
      task: updateResult.recordset[0],
    });

  } catch (error) {
    console.error('Update Worker task error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to update the Worker task.',
    });
  }
});

// ==================================================
// PERMANENT OFFICER - WORKER TEAM MANAGEMENT
// ==================================================

// GET WORKERS IN THE OFFICER'S MUNICIPALITY AND WARD
// GET /api/workers/team

router.get('/team', verifyToken, async (req, res) => {
  try {
    const officerId = getUserId(req);

    if (!officerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    const officer = await getApprovedOfficer(officerId);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can manage workers.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), String(officer.WardNumber))
      .input('officerId', sql.NVarChar(128), officerId)
      .query(`
        SELECT
          u.FirebaseUID AS workerId,
          u.FullName AS name,
          u.Email AS email,
          u.Phone AS phone,
          u.Approved AS isActive,
          a.OfficerID AS assignedOfficerId,

          CASE
            WHEN a.OfficerID = @officerId
              THEN CAST(1 AS BIT)
            ELSE CAST(0 AS BIT)
          END AS isAssignedToMe,

          CASE
            WHEN a.OfficerID IS NOT NULL
              AND a.OfficerID <> @officerId
              THEN CAST(1 AS BIT)
            ELSE CAST(0 AS BIT)
          END AS assignedElsewhere

        FROM dbo.Users u

        LEFT JOIN dbo.WorkerOfficerAssignments a
          ON a.WorkerID = u.FirebaseUID
          AND a.IsActive = 1

        WHERE
          LOWER(u.Role) = 'worker'
          AND u.Municipality = @municipality
          AND u.WardNumber = @wardNumber

        ORDER BY u.FullName;
      `);

    return res.status(200).json({
      success: true,
      workers: result.recordset,
    });

  } catch (error) {
    console.error('Get officer team error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to load team workers.',
    });
  }
});

// ==================================================
// ASSIGN WORKER TO OFFICER'S PERMANENT TEAM
// POST /api/workers/team/assign
// ==================================================

router.post('/team/assign', verifyToken, async (req, res) => {
  try {
    const officerId = getUserId(req);
    const { workerId } = req.body;

    if (!officerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    if (typeof workerId !== 'string' || !workerId.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Worker ID is required.',
      });
    }

    const officer = await getApprovedOfficer(officerId);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can assign workers.',
      });
    }

    const pool = await connectDB();

    const workerResult = await pool.request()
      .input('workerId', sql.NVarChar(128), workerId.trim())
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), String(officer.WardNumber))
      .query(`
        SELECT FirebaseUID
        FROM dbo.Users
        WHERE FirebaseUID = @workerId
          AND LOWER(Role) = 'worker'
          AND Approved = 1
          AND Municipality = @municipality
          AND WardNumber = @wardNumber;
      `);

    if (workerResult.recordset.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Active worker not found in your municipality and ward.',
      });
    }

    const existing = await pool.request()
      .input('workerId', sql.NVarChar(128), workerId.trim())
      .query(`
        SELECT AssignmentID
        FROM dbo.WorkerOfficerAssignments
        WHERE WorkerID = @workerId
          AND IsActive = 1;
      `);

    if (existing.recordset.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'This worker is already assigned to an officer.',
      });
    }

    await pool.request()
      .input('workerId', sql.NVarChar(128), workerId.trim())
      .input('officerId', sql.NVarChar(128), officerId)
      .input('municipality', sql.NVarChar(300), officer.Municipality)
      .input('wardNumber', sql.NVarChar(60), String(officer.WardNumber))
      .query(`
        INSERT INTO dbo.WorkerOfficerAssignments (
          WorkerID,
          OfficerID,
          Municipality,
          WardNumber,
          AssignedAt,
          IsActive
        )
        VALUES (
          @workerId,
          @officerId,
          @municipality,
          @wardNumber,
          SYSUTCDATETIME(),
          1
        );
      `);

    return res.status(200).json({
      success: true,
      message: 'Worker successfully added to your team.',
    });

  } catch (error) {
    console.error('Assign team worker error:', error);

    if (error.number === 2601 || error.number === 2627) {
      return res.status(409).json({
        success: false,
        message: 'This worker is already assigned to an officer.',
      });
    }

    return res.status(500).json({
      success: false,
      message: 'Unable to assign worker.',
    });
  }
});

// ==================================================
// REMOVE WORKER FROM OFFICER'S PERMANENT TEAM
// DELETE /api/workers/team/:workerId
// ==================================================

router.delete('/team/:workerId', verifyToken, async (req, res) => {
  try {
    const officerId = getUserId(req);
    const workerId = req.params.workerId;

    if (!officerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    const officer = await getApprovedOfficer(officerId);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can manage workers.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('workerId', sql.NVarChar(128), workerId)
      .input('officerId', sql.NVarChar(128), officerId)
      .input('municipality', sql.NVarChar(300), officer.Municipality)
      .input('wardNumber', sql.NVarChar(60), String(officer.WardNumber))
      .query(`
        UPDATE dbo.WorkerOfficerAssignments
        SET IsActive = 0
        WHERE WorkerID = @workerId
          AND OfficerID = @officerId
          AND Municipality = @municipality
          AND WardNumber = @wardNumber
          AND IsActive = 1;
      `);

    if (result.rowsAffected[0] === 0) {
      return res.status(404).json({
        success: false,
        message: 'Worker is not assigned to your team.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Worker removed from your team successfully.',
    });

  } catch (error) {
    console.error('Remove team worker error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to remove worker from your team.',
    });
  }
});

// ==================================================
// OFFICER: GET AVAILABLE WORKERS IN THEIR WARD
// GET /api/workers/available
// ==================================================

router.get('/available', verifyToken, async (req, res) => {
  try {
    const officerId = getUserId(req);

    if (!officerId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication required.',
      });
    }

    const officer = await getApprovedOfficer(officerId);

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
        SELECT
          FirebaseUID,
          FullName,
          Email,
          Phone,
          Municipality,
          WardNumber
        FROM Users
        WHERE LOWER(Role) = 'worker'
          AND Approved = 1
          AND Municipality = @municipality
          AND WardNumber = @wardNumber
        ORDER BY FullName ASC
      `);

    return res.status(200).json({
      success: true,
      workers: result.recordset,
    });

  } catch (error) {
    console.error('Get available Workers error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve available Workers.',
    });
  }
});

// ==================================================
// ADMIN: CREATE WORKER
// POST /api/workers/admin/workers
// ==================================================

router.post('/admin/workers', verifyToken, async (req, res) => {
  let firebaseUser = null;

  try {
    // Verify administrator access.
    const admin = await getApprovedAdmin(req);

    if (!admin) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const {
      fullName,
      email,
      password,
      phone,
      municipality,
      wardNumber,
    } = req.body;

    // Validate required fields.
    if (
      !fullName?.trim() ||
      !email?.trim() ||
      !password ||
      !phone?.trim() ||
      !municipality?.trim() ||
      wardNumber === undefined ||
      wardNumber === null ||
      !String(wardNumber).trim()
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please complete all worker details.',
      });
    }

    if (password.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must contain at least 6 characters.',
      });
    }

    const cleanName = fullName.trim();
    const cleanEmail = email.trim().toLowerCase();
    const cleanPhone = phone.trim();
    const cleanMunicipality = municipality.trim();
    const cleanWard = String(wardNumber).trim();

    const pool = await connectDB();

    // Check whether this email already exists in SQL.
    const existingUser = await pool.request()
      .input('email', sql.NVarChar(255), cleanEmail)
      .query(`
        SELECT FirebaseUID
        FROM Users
        WHERE LOWER(Email) = @email
      `);

    if (existingUser.recordset.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'An account with this email already exists.',
      });
    }

    // Create the Firebase Authentication account.
    firebaseUser = await auth.createUser({
      email: cleanEmail,
      password: password,
      displayName: cleanName,
      phoneNumber: undefined,
      disabled: false,
    });

    // Save the worker profile in SQL Server.
    await pool.request()
      .input('uid', sql.NVarChar(128), firebaseUser.uid)
      .input('name', sql.NVarChar(255), cleanName)
      .input('email', sql.NVarChar(255), cleanEmail)
      .input('phone', sql.NVarChar(30), cleanPhone)
      .input('municipality', sql.NVarChar(150), cleanMunicipality)
      .input('wardNumber', sql.NVarChar(30), cleanWard)
      .query(`
        INSERT INTO Users (
          FirebaseUID,
          FullName,
          Email,
          Phone,
          Role,
          Municipality,
          WardNumber,
          Approved,
          CreatedAt,
          UpdatedAt
        )
        VALUES (
          @uid,
          @name,
          @email,
          @phone,
          'worker',
          @municipality,
          @wardNumber,
          1,
          SYSUTCDATETIME(),
          SYSUTCDATETIME()
        )
      `);

    return res.status(201).json({
      success: true,
      message: 'Worker account created successfully.',
      worker: {
        workerId: firebaseUser.uid,
        name: cleanName,
        email: cleanEmail,
        phone: cleanPhone,
        municipality: cleanMunicipality,
        wardNumber: cleanWard,
        isActive: true,
      },
    });

  } catch (error) {
    console.error('Admin create worker error:', error);

    // If SQL insertion fails, remove the Firebase account
    // to prevent an orphaned Authentication account.
    if (firebaseUser?.uid) {
      try {
        await auth.deleteUser(firebaseUser.uid);
      } catch (rollbackError) {
        console.error(
          'Firebase worker rollback error:',
          rollbackError.message
        );
      }
    }

    if (error.code === 'auth/email-already-exists') {
      return res.status(409).json({
        success: false,
        message: 'This email is already registered in Firebase.',
      });
    }

    if (error.code === 'auth/invalid-password') {
      return res.status(400).json({
        success: false,
        message: 'The password does not meet Firebase requirements.',
      });
    }

    return res.status(500).json({
      success: false,
      message: 'Unable to create worker account.',
    });
  }
});

// ==================================================
// EXPORT ROUTER
// ==================================================


// ==================================================
// ADMIN: GET ALL WORKERS
// GET /api/workers/admin/workers
// ==================================================

router.get('/admin/workers', verifyToken, async (req, res) => {
  try {
    const admin = await getApprovedAdmin(req);

    if (!admin) {
      return res.status(403).json({
        success: false,
        message: 'Admin access required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request().query(`
      SELECT
        FirebaseUID AS id,
        FirebaseUID AS workerId,
        FullName AS name,
        Email AS email,
        Phone AS phone,
        Municipality AS municipality,
        WardNumber AS wardNumber,
        Approved AS isActive,
        CreatedAt AS createdAt
      FROM Users
      WHERE LOWER(Role) = 'worker'
      ORDER BY FullName ASC
    `);

    return res.status(200).json({
      success: true,
      workers: result.recordset,
    });

  } catch (error) {
    console.error('Admin get workers error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve workers.',
    });
  }
});


// ==================================================
// ADMIN: ACTIVATE OR DEACTIVATE WORKER
// PATCH /api/workers/admin/workers/:workerId/status
// ==================================================

router.patch(
  '/admin/workers/:workerId/status',
  verifyToken,
  async (req, res) => {
    try {
      const admin = await getApprovedAdmin(req);

      if (!admin) {
        return res.status(403).json({
          success: false,
          message: 'Admin access required.',
        });
      }

      const workerId = req.params.workerId;
      const { isActive } = req.body;

      if (typeof isActive !== 'boolean') {
        return res.status(400).json({
          success: false,
          message: 'Please provide a valid worker status.',
        });
      }

      const pool = await connectDB();

      const result = await pool.request()
        .input('workerId', sql.NVarChar(128), workerId)
        .input('isActive', sql.Bit, isActive)
        .query(`
          UPDATE Users
          SET
            Approved = @isActive,
            UpdatedAt = SYSUTCDATETIME()
          OUTPUT
            INSERTED.FirebaseUID AS workerId,
            INSERTED.FullName AS name,
            INSERTED.Approved AS isActive
          WHERE FirebaseUID = @workerId
            AND LOWER(Role) = 'worker'
        `);

      if (result.recordset.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'Worker not found.',
        });
      }

      return res.status(200).json({
        success: true,
        message: isActive
          ? 'Worker activated successfully.'
          : 'Worker deactivated successfully.',
        worker: result.recordset[0],
      });

    } catch (error) {
      console.error('Admin update worker status error:', error);

      return res.status(500).json({
        success: false,
        message: 'Unable to update worker status.',
      });
    }
  }
);

module.exports = router;
