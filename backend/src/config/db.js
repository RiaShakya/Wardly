
const sql = require('mssql/msnodesqlv8');
const path = require('path');

require('dotenv').config({
  path: path.resolve(__dirname, '../../.env'),
});

const config = {
  server: process.env.DB_SERVER,
  database: process.env.DB_DATABASE,

  driver: 'ODBC Driver 18 for SQL Server',

  options: {
    trustedConnection: true,
    trustServerCertificate: true,
  },
};

const connectDB = async () => {
  try {
    const pool = await sql.connect(config);

    console.log('SQL Server connected successfully!');

    return pool;
  } catch (error) {
    console.error('SQL Server connection failed:', error.message);
    throw error;
  }
};

module.exports = { sql, connectDB };
