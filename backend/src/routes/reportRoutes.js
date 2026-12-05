
const express = require("express");
const router = express.Router();

const { db, admin } = require("../config/firebase");
const verifyToken = require("../middleware/authMiddleware");

const VALID_STATUSES = [
  "Pending",
  "In Progress",
  "Resolved",
  "Rejected",
];

// All routes below require Firebase authentication.
router.use(verifyToken);

// --------------------------------------------------
// HELPER: CHECK ADMIN
// --------------------------------------------------

function isAdmin(req) {
  return req.user.admin === true;
}

// --------------------------------------------------
// HELPER: GET APPROVED OFFICER
// --------------------------------------------------

async function getApprovedOfficer(uid) {
  const officerDoc = await db.collection("officers").doc(uid).get();

  if (!officerDoc.exists) {
    return null;
  }

  const officer = officerDoc.data();

  if (officer.approved !== true) {
    return null;
  }

  return officer;
}

// --------------------------------------------------
// 1. CITIZEN: SUBMIT A COMPLAINT
// POST /api/reports
// --------------------------------------------------

router.post("/", async (req, res) => {
  try {
    const uid = req.user.uid;

    // Verify that the authenticated user is a citizen.
    const userDoc = await db.collection("users").doc(uid).get();

    if (!userDoc.exists || userDoc.data().role !== "citizen") {
      return res.status(403).json({
        success: false,
        message: "Only citizens can submit complaints",
      });
    }

    const {
      title,
      category,
      description,
      location,
      municipalityId,
      municipality,
      wardNumber,
      imageUrl,
    } = req.body;

    // Validate required fields.
    if (
      !title ||
      !category ||
      !description ||
      !location ||
      !municipalityId ||
      !municipality ||
      !wardNumber
    ) {
      return res.status(400).json({
        success: false,
        message: "All complaint and incident-location fields are required",
      });
    }

    const reportRef = db.collection("reports").doc();

    const reportData = {
      citizenId: uid,
      title: String(title).trim(),
      category: String(category).trim(),
      description: String(description).trim(),
      location: String(location).trim(),

      // Actual incident location, not citizen home location.
      municipalityId: String(municipalityId).trim(),
      municipality: String(municipality).trim(),
      wardNumber: String(wardNumber).trim(),

      status: "Pending",
      imageUrl: imageUrl || null,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    await reportRef.set(reportData);

    return res.status(201).json({
      success: true,
      message: "Complaint submitted successfully",
      reportId: reportRef.id,
      report: reportData,
    });
  } catch (error) {
    console.error("Submit report error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to submit complaint",
    });
  }
});

// --------------------------------------------------
// 2. CITIZEN: VIEW OWN COMPLAINTS
// GET /api/reports/my
// --------------------------------------------------

router.get("/my", async (req, res) => {
  try {
    const uid = req.user.uid;

    const snapshot = await db
      .collection("reports")
      .where("citizenId", "==", uid)
      .get();

    const reports = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));

    reports.sort((a, b) => {
      const dateA = a.createdAt?.toMillis?.() || 0;
      const dateB = b.createdAt?.toMillis?.() || 0;
      return dateB - dateA;
    });

    return res.json({
      success: true,
      count: reports.length,
      reports,
    });
  } catch (error) {
    console.error("My reports error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to retrieve your complaints",
    });
  }
});

// --------------------------------------------------
// 3. OFFICER: VIEW COMPLAINTS IN ASSIGNED WARD
// GET /api/reports/officer/ward
// --------------------------------------------------

router.get("/officer/ward", async (req, res) => {
  try {
    const uid = req.user.uid;

    const officer = await getApprovedOfficer(uid);

    if (!officer) {
      return res.status(403).json({
        success: false,
        message: "Approved officer access is required",
      });
    }

    if (!officer.municipality || !officer.wardNumber) {
      return res.status(400).json({
        success: false,
        message: "Officer municipality or ward is missing",
      });
    }

    const snapshot = await db
      .collection("reports")
      .where("municipality", "==", officer.municipality)
      .where("wardNumber", "==", officer.wardNumber)
      .get();

    const reports = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));

    reports.sort((a, b) => {
      const dateA = a.createdAt?.toMillis?.() || 0;
      const dateB = b.createdAt?.toMillis?.() || 0;
      return dateB - dateA;
    });

    return res.json({
      success: true,
      municipality: officer.municipality,
      wardNumber: officer.wardNumber,
      count: reports.length,
      reports,
    });
  } catch (error) {
    console.error("Officer reports error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to retrieve ward complaints",
    });
  }
});

// --------------------------------------------------
// 4. ADMIN: VIEW ALL COMPLAINTS
// GET /api/reports/admin/all
// --------------------------------------------------

router.get("/admin/all", async (req, res) => {
  try {
    if (!isAdmin(req)) {
      return res.status(403).json({
        success: false,
        message: "Admin access is required",
      });
    }

    const snapshot = await db.collection("reports").get();

    const reports = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
    }));

    reports.sort((a, b) => {
      const dateA = a.createdAt?.toMillis?.() || 0;
      const dateB = b.createdAt?.toMillis?.() || 0;
      return dateB - dateA;
    });

    return res.json({
      success: true,
      count: reports.length,
      reports,
    });
  } catch (error) {
    console.error("Admin reports error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to retrieve all complaints",
    });
  }
});

// --------------------------------------------------
// 5. ADMIN / APPROVED OFFICER: UPDATE REPORT STATUS
// PATCH /api/reports/:reportId/status
// --------------------------------------------------

router.patch("/:reportId/status", async (req, res) => {
  try {
    const uid = req.user.uid;
    const { reportId } = req.params;
    const { status } = req.body;

    if (!VALID_STATUSES.includes(status)) {
      return res.status(400).json({
        success: false,
        message: "Invalid complaint status",
      });
    }

    const reportRef = db.collection("reports").doc(reportId);
    const reportDoc = await reportRef.get();

    if (!reportDoc.exists) {
      return res.status(404).json({
        success: false,
        message: "Complaint not found",
      });
    }

    const report = reportDoc.data();

    // Admin can update any report.
    if (!isAdmin(req)) {
      const officer = await getApprovedOfficer(uid);

      if (!officer) {
        return res.status(403).json({
          success: false,
          message: "Only admins or approved officers can update status",
        });
      }

      // Check the report's actual incident municipality and ward.
      if (
        !report.municipality ||
        !report.wardNumber ||
        report.municipality !== officer.municipality ||
        report.wardNumber !== officer.wardNumber
      ) {
        return res.status(403).json({
          success: false,
          message: "You cannot update complaints outside your assigned ward",
        });
      }
    }

    await reportRef.update({
      status,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return res.json({
      success: true,
      message: "Complaint status updated successfully",
      reportId,
      status,
    });
  } catch (error) {
    console.error("Update report status error:", error);

    return res.status(500).json({
      success: false,
      message: "Failed to update complaint status",
    });
  }
});

module.exports = router;
