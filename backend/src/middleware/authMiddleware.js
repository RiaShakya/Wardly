
const { auth } = require("../config/firebase");
const { sql, connectDB } = require("../config/db");

// Verify Firebase authentication token
const verifyToken = async (req, res, next) => {
  try {
    const authorization = req.headers.authorization;

    if (!authorization || !authorization.startsWith("Bearer ")) {
      return res.status(401).json({
        success: false,
        message: "Authentication token is required",
      });
    }

    const token = authorization.split(" ")[1];
    const decodedToken = await auth.verifyIdToken(token);

    req.user = decodedToken;

    next();
  } catch (error) {
    console.error("Authentication error:", error.message);

    return res.status(401).json({
      success: false,
      message: "Invalid or expired authentication token",
    });
  }
};

// Verify Admin using Firebase custom claim AND SQL Server
const verifyAdmin = async (req, res, next) => {
  try {
    // Check Firebase Admin custom claim
    if (req.user?.admin !== true) {
      return res.status(403).json({
        success: false,
        message: "Access denied. Admin permission required.",
      });
    }

    // Check matching Admin profile in SQL Server
    const pool = await connectDB();

    const result = await pool
      .request()
      .input("firebaseUID", sql.NVarChar(128), req.user.uid)
      .query(`
        SELECT TOP 1 FirebaseUID
        FROM dbo.Users
        WHERE FirebaseUID = @firebaseUID
          AND Role = 'Admin'
          AND Approved = 1
      `);

    if (result.recordset.length === 0) {
      return res.status(403).json({
        success: false,
        message: "Admin profile not found or not approved.",
      });
    }

    next();
  } catch (error) {
    console.error("Admin authorization error:", error.message);

    return res.status(500).json({
      success: false,
      message: "Unable to verify Admin permissions.",
    });
  }
};

module.exports = verifyToken;
module.exports.verifyAdmin = verifyAdmin;
