
const { sql, connectDB } = require('../config/db');

// Create a notification for a user
const createNotification = async ({
  recipientId,
  title,
  message,
  type,
  relatedId = null,
}) => {
  try {
    const pool = await connectDB();

    await pool.request()
      .input('RecipientID', sql.NVarChar(128), recipientId)
      .input('Title', sql.NVarChar(200), title)
      .input('Message', sql.NVarChar(sql.MAX), message)
      .input('Type', sql.NVarChar(50), type)
      .input('RelatedID', sql.BigInt, relatedId)
      .query(`
        INSERT INTO Notifications
        (
          RecipientID,
          Title,
          Message,
          Type,
          RelatedID,
          IsRead,
          CreatedAt
        )
        VALUES
        (
          @RecipientID,
          @Title,
          @Message,
          @Type,
          @RelatedID,
          0,
          SYSUTCDATETIME()
        )
      `);

    return true;
  } catch (error) {
    console.error('Notification creation error:', error.message);
    return false;
  }
};

module.exports = { createNotification };
