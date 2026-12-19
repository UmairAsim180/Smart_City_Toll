const path = require('path');
const express = require('express');
const pool = require('./db');
const queries = require('./queries');

const app = express();
const port = process.env.PORT || 3000;

app.use(express.json());
app.use(express.static(path.join(__dirname, '..', 'frontend')));

function sendDatabaseError(res, error) {
  res.status(400).json({
    error: error.sqlMessage || error.message,
    code: error.code
  });
}

app.get('/api/owners', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.getOwners);
    res.json(rows);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.post('/api/owners', async (req, res) => {
  try {
    const { cnic, full_name, phone, email, address } = req.body;
    const [result] = await pool.query(queries.insertOwner, [cnic, full_name, phone, email, address]);
    res.json({ message: 'Owner created successfully.', data: result });
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.put('/api/owners/:id', async (req, res) => {
  try {
    const { cnic, full_name, phone, email, address } = req.body;
    const [result] = await pool.query(queries.updateOwner, [
      cnic, full_name, phone, email, address, req.params.id
    ]);
    res.json({ message: 'Owner updated successfully.', data: result });
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.delete('/api/owners/:id', async (req, res) => {
  try {
    const [result] = await pool.query(queries.deleteOwner, [req.params.id]);
    res.json({ message: 'Owner deleted successfully.', data: result });
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.get('/api/vehicles', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.getVehicles);
    res.json(rows);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.post('/api/vehicles', async (req, res) => {
  try {
    const { plate_no, owner_id, make, model, color, registration_city } = req.body;
    const [result] = await pool.query(queries.insertVehicle, [
      plate_no, owner_id, make, model, color, registration_city
    ]);
    res.json({ message: 'Vehicle created successfully.', data: result });
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.put('/api/vehicles/:plate', async (req, res) => {
  try {
    const { owner_id, make, model, color, registration_city } = req.body;
    const [result] = await pool.query(queries.updateVehicle, [
      owner_id, make, model, color, registration_city, req.params.plate
    ]);
    res.json({ message: 'Vehicle updated successfully.', data: result });
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.delete('/api/vehicles/:plate', async (req, res) => {
  try {
    const [result] = await pool.query(queries.deleteVehicle, [req.params.plate]);
    res.json({ message: 'Vehicle deleted successfully.', data: result });
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.get('/api/search/plate/:plate', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.searchByPlate, [req.params.plate]);
    res.json(rows);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.get('/api/search/unfined-violations', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.unfinedViolations);
    res.json(rows);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.get('/api/search/owner-unpaid/:ownerId', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.ownerUnpaid, [req.params.ownerId]);
    res.json(rows);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.get('/api/report/fines-per-owner', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.finesReport);
    res.json(rows[0]);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.get('/api/report/toll-revenue', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.tollRevenue);
    res.json(rows[0]);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

app.get('/api/report/challan-status', async (req, res) => {
  try {
    const [rows] = await pool.query(queries.challanStatus);
    res.json(rows);
  } catch (error) {
    sendDatabaseError(res, error);
  }
});

async function startServer() {
  try {
    await pool.query(queries.connectionCheck);
    console.log('Connected to MySQL: toll_system');
    app.listen(port, () => {
      console.log(`Server listening on port ${port}`);
    });
  } catch (error) {
    console.error(error);
    process.exit(1);
  }
}

startServer();
