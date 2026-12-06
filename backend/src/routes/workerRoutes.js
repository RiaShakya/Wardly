
const express = require('express');
const { connectDB, sql } = require('../config/db');
const verifyToken = require('../middleware/authMiddleware');
const { createNotification } = require('../services/notificationService');

const router = express.Router();

// --------------------------------------------------
// CHECK APPROVED OFFICER
// --------------------------------------------------

async function getApprovedOfficer(uid) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID, Role, Municipality, WardNumber, Approved
      FROM Users
      WHERE FirebaseUID = @uid
    `);

  if (result.recordset.length === 0) return null;

  const officer = result.recordset[0];

  if (
    String(officer.Role).toLowerCase() !== 'officer' ||
    officer.Approved !== true
  ) {
    return null;
  }

  return officer;
}

// --------------------------------------------------
// CHECK WORKER ACCOUNT
// --------------------------------------------------

async function getWorker(uid) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('uid', sql.NVarChar(128), uid)
    .query(`
      SELECT FirebaseUID, FullName, Role, Municipality, WardNumber
      FROM Users
      WHERE FirebaseUID = @uid
    `);

  if (result.recordset.length === 0) return null;

  const worker = result.recordset[0];

  if (String(worker.Role).toLowerCase() !== 'worker') {
    return null;
  }

  return worker;
}

// --------------------------------------------------
// OFFICER: ASSIGN REPORT TO WORKER
// POST /api/workers/assign
// --------------------------------------------------

router.post('/assign', verifyToken, async (req, res) => {
  try {
    const officer = await getApprovedOfficer(req.user.uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'An approved Officer account is required.',
      });
    }

    const { reportId, workerId } = req.body;

    const id = Number(reportId);

    if (!Number.isInteger(id) || id <= 0 || !workerId) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a valid report ID and Worker ID.',
      });
    }

    const pool = await connectDB();

    // Find the report.
    const reportResult = await pool.request()
      .input('reportId', sql.BigInt, id)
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

    // Make sure the report belongs to this Officer's ward.
    if (
      String(report.Municipality).toLowerCase() !==
        String(officer.Municipality).toLowerCase() ||
      String(report.WardNumber) !== String(officer.WardNumber)
    ) {
      return res.status(403).json({
        success: false,
        message: 'You cannot assign reports outside your ward.',
      });
    }

    if (String(report.Status).toLowerCase() === 'resolved') {
      return res.status(400).json({
        success: false,
        message: 'A resolved report cannot be assigned.',
      });
    }

    // Find the Worker.
    const worker = await getWorker(workerId);

    if (!worker) {
      return res.status(404).json({
        success: false,
        message: 'Worker account not found.',
      });
    }

    // Worker must belong to the same municipality and ward.
    if (
      String(worker.Municipality).toLowerCase() !==
        String(officer.Municipality).toLowerCase() ||
      String(worker.WardNumber) !== String(officer.WardNumber)
    ) {
      return res.status(403).json({
        success: false,
        message: 'You can only assign tasks to Workers in your ward.',
      });
    }

    // Prevent another active task for the same report.
    const existingTask = await pool.request()
      .input('reportId', sql.BigInt, id)
      .query(`
        SELECT TOP 1 TaskID
        FROM WorkerTasks
        WHERE ReportID = @reportId
          AND LOWER(Status) IN ('assigned', 'in progress')
      `);

    if (existingTask.recordset.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'This report already has an active Worker task.',
      });
    }

    // Create the Worker task and update the report.
    const taskResult = await pool.request()
      .input('reportId', sql.BigInt, id)
      .input('workerId', sql.NVarChar(128), workerId)
      .input('officerId', sql.NVarChar(128), req.user.uid)
      .input('title', sql.NVarChar(200), report.Title)
      .input('description', sql.NVarChar(sql.MAX), report.Description || '')
      .input('location', sql.NVarChar(sql.MAX), report.Location)
      .query(`
        BEGIN TRANSACTION;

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
        );

        UPDATE Reports
        SET
          Status = 'In Progress',
          AssignedOfficerID = @officerId,
          UpdatedAt = SYSUTCDATETIME()
        WHERE ReportID = @reportId;

        COMMIT TRANSACTION;
      `);

    // Notify the Worker.
    await createNotification({
      recipientId: workerId,
      title: 'New Task Assigned',
      message: `You have been assigned a new task: "${report.Title}".`,
      type: 'TASK_ASSIGNED',
      relatedId: id,
    });

    // Notify the Citizen.
    if (String(report.Status) !== 'In Progress') {
      await createNotification({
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
      task: taskResult.recordset[0],
    });

  } catch (error) {
    console.error('Assign Worker task error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to assign the Worker task.',
    });
  }
});

// --------------------------------------------------
// WORKER: GET MY ASSIGNED TASKS
// GET /api/workers/my-tasks
// --------------------------------------------------

router.get('/my-tasks', verifyToken, async (req, res) => {
  try {
    const worker = await getWorker(req.user.uid);

    if (!worker) {
      return res.status(403).json({
        success: false,
        message: 'A Worker account is required.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('workerId', sql.NVarChar(128), req.user.uid)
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

    return res.json({
      success: true,
      tasks: result.recordset,
    });

  } catch (error) {
    console.error('Get Worker tasks error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve Worker tasks.',
    });
  }
});

// --------------------------------------------------
// WORKER: GET ONE TASK
// GET /api/workers/task/:id
// --------------------------------------------------

router.get('/task/:id', verifyToken, async (req, res) => {
  try {
    const worker = await getWorker(req.user.uid);

    if (!worker) {
      return res.status(403).json({
        success: false,
        message: 'A Worker account is required.',
      });
    }

    const taskId = Number(req.params.id);

    if (!Number.isInteger(taskId) || taskId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task ID.',
      });
    }

    const pool = await connectDB();

    const result = await pool.request()
      .input('taskId', sql.BigInt, taskId)
      .input('workerId', sql.NVarChar(128), req.user.uid)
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

    return res.json({
      success: true,
      task: result.recordset[0],
    });

  } catch (error) {
    console.error('Get Worker task error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve task details.',
    });
  }
});

// --------------------------------------------------
// WORKER: UPDATE TASK STATUS
// PUT /api/workers/task/:id/status
// --------------------------------------------------

router.put('/task/:id/status', verifyToken, async (req, res) => {
  try {
    const worker = await getWorker(req.user.uid);

    if (!worker) {
      return res.status(403).json({
        success: false,
        message: 'A Worker account is required.',
      });
    }

    const taskId = Number(req.params.id);
    const { status, completionNotes, completionImageUrl } = req.body;

    if (!Number.isInteger(taskId) || taskId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task ID.',
      });
    }

    if (!['In Progress', 'Completed'].includes(status)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task status.',
      });
    }

    if (
      status === 'Completed' &&
      !String(completionNotes || '').trim() &&
      !String(completionImageUrl || '').trim()
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please provide completion notes or an image URL.',
      });
    }

    const pool = await connectDB();

    // Only the Worker assigned to this task can update it.
    const taskResult = await pool.request()
      .input('taskId', sql.BigInt, taskId)
      .input('workerId', sql.NVarChar(128), req.user.uid)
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

    if (String(task.Status).toLowerCase() === 'completed') {
      return res.status(400).json({
        success: false,
        message: 'This task has already been completed.',
      });
    }

    const updateResult = await pool.request()
      .input('taskId', sql.BigInt, taskId)
      .input('workerId', sql.NVarChar(128), req.user.uid)
      .input('status', sql.NVarChar(60), status)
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
            WHEN @status = 'Completed' THEN SYSUTCDATETIME()
            ELSE NULL
          END
        OUTPUT INSERTED.*
        WHERE TaskID = @taskId
          AND WorkerID = @workerId
      `);

    // Notify Citizen when the task starts.
    if (status === 'In Progress') {
      await createNotification({
        recipientId: task.CitizenID,
        title: 'Work Has Started',
        message: `Work on your report "${task.ReportTitle}" has started.`,
        type: 'REPORT_STATUS_UPDATED',
        relatedId: task.ReportID,
      });
    }

    // Notify Officer and Citizen when work is completed.
    if (status === 'Completed') {
      if (task.AssignedBy) {
        await createNotification({
          recipientId: task.AssignedBy,
          title: 'Worker Task Completed',
          message: `The Worker has completed the task "${task.Title}". Please verify the work.`,
          type: 'TASK_COMPLETED',
          relatedId: task.ReportID,
        });
      }

      await createNotification({
        recipientId: task.CitizenID,
        title: 'Work Completed - Awaiting Verification',
        message: `Work on your report "${task.ReportTitle}" has been completed and is awaiting Officer verification.`,
        type: 'TASK_COMPLETED',
        relatedId: task.ReportID,
      });
    }

    return res.json({
      success: true,
      message: 'Task updated successfully.',
      task: updateResult.recordset[0],
    });

  } catch (error) {
    console.error('Update Worker task error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to update the Worker task.',
    });
  }
});

// ==========================================
// PERMANENT OFFICER - WORKER TEAM MANAGEMENT
// ==========================================

// GET WORKERS IN THE OFFICER'S MUNICIPALITY AND WARD
router.get('/team', verifyToken, async (req, res) => {
  try {
    const officerId = req.user.uid || req.user.user_id || req.user.sub;

    const officer = await getApprovedOfficer(officerId);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can manage workers.',
      });
    }

    const pool = await sql.connect();

    const result = await pool.request()
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), officer.WardNumber)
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
            WHEN a.OfficerID = @officerId THEN CAST(1 AS BIT)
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


// ASSIGN A WORKER TO THE LOGGED-IN OFFICER
router.post('/team/assign', verifyToken, async (req, res) => {
  try {
    const officerId = req.user.uid || req.user.user_id || req.user.sub;
    const { workerId } = req.body;

    if (!workerId) {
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

    const pool = await sql.connect();

    // Confirm that the worker belongs to this exact municipality and ward.
    const workerResult = await pool.request()
      .input('workerId', sql.NVarChar(128), workerId)
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), officer.WardNumber)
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

    // Prevent assigning a worker who already belongs to another officer.
    const existing = await pool.request()
      .input('workerId', sql.NVarChar(128), workerId)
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
      .input('workerId', sql.NVarChar(128), workerId)
      .input('officerId', sql.NVarChar(128), officerId)
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), officer.WardNumber)
      .query(`
        INSERT INTO dbo.WorkerOfficerAssignments
          (WorkerID, OfficerID, Municipality, WardNumber, AssignedAt, IsActive)
        VALUES
          (@workerId, @officerId, @municipality, @wardNumber, SYSUTCDATETIME(), 1);
      `);

    return res.status(200).json({
      success: true,
      message: 'Worker successfully added to your team.',
    });
  } catch (error) {
    console.error('Assign team worker error:', error);

    // Handles a simultaneous assignment attempt caught by the unique index.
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


// REMOVE A WORKER FROM THE LOGGED-IN OFFICER'S TEAM
router.delete('/team/:workerId', verifyToken, async (req, res) => {
  try {
    const officerId = req.user.uid || req.user.user_id || req.user.sub;
    const { workerId } = req.params;

    const officer = await getApprovedOfficer(officerId);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: 'Only approved officers can manage workers.',
      });
    }

    const pool = await sql.connect();

    const result = await pool.request()
      .input('workerId', sql.NVarChar(128), workerId)
      .input('officerId', sql.NVarChar(128), officerId)
      .input('municipality', sql.NVarChar(150), officer.Municipality)
      .input('wardNumber', sql.NVarChar(30), officer.WardNumber)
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

module.exports = router;

// --------------------------------------------------
// OFFICER: GET WORKERS IN THEIR WARD
// GET /api/workers/available
// --------------------------------------------------

router.get('/available', verifyToken, async (req, res) => {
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
      .input(
        'municipality',
        sql.NVarChar(150),
        officer.Municipality
      )
      .input(
        'wardNumber',
        sql.NVarChar(30),
        String(officer.WardNumber)
      )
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
          AND Municipality = @municipality
          AND WardNumber = @wardNumber
        ORDER BY FullName ASC
      `);

    return res.json({
      success: true,
      workers: result.recordset,
    });

  } catch (error) {
    console.error('Get available Workers error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Unable to retrieve available Workers.',
    });
  }
});
