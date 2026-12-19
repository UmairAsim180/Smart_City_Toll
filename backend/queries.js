module.exports = {
  connectionCheck: 'SELECT 1',

  getOwners: 'SELECT * FROM Vehicle_Owner ORDER BY owner_id',
  insertOwner: 'INSERT INTO Vehicle_Owner (cnic, full_name, phone, email, address) VALUES (?, ?, ?, ?, ?)',
  updateOwner: 'UPDATE Vehicle_Owner SET cnic = ?, full_name = ?, phone = ?, email = ?, address = ? WHERE owner_id = ?',
  deleteOwner: 'DELETE FROM Vehicle_Owner WHERE owner_id = ?',
  getVehicles: 'SELECT * FROM Vehicle ORDER BY plate_no',
  insertVehicle: 'INSERT INTO Vehicle (plate_no, owner_id, make, model, color, registration_city) VALUES (?, ?, ?, ?, ?, ?)',
  updateVehicle: 'UPDATE Vehicle SET owner_id = ?, make = ?, model = ?, color = ?, registration_city = ? WHERE plate_no = ?',
  deleteVehicle: 'DELETE FROM Vehicle WHERE plate_no = ?',

  searchByPlate: `
    SELECT v.plate_no, o.full_name, tv.violation_id, tv.\`timestamp\` AS violation_time,
           vt.description, vt.base_fine_amount, fc.challan_id, fc.total_amount,
           fc.status AS challan_status
    FROM Vehicle v
    JOIN Vehicle_Owner o     ON o.owner_id = v.owner_id
    JOIN Traffic_Violation tv ON tv.plate_no = v.plate_no
    JOIN Violation_Type vt   ON vt.violation_code = tv.violation_code
    LEFT JOIN Fine_Challan fc ON fc.violation_id = tv.violation_id
    WHERE v.plate_no = ?
  `,
  unfinedViolations: `
    SELECT violation_id, plate_no, violation_code, \`timestamp\`
    FROM Traffic_Violation
    WHERE violation_id NOT IN (SELECT violation_id FROM Fine_Challan
                               WHERE violation_id IS NOT NULL)
  `,
  ownerUnpaid: `
    SELECT o.owner_id, o.full_name, v.plate_no, fc.challan_id, fc.total_amount,
           fc.due_date, fc.status
    FROM Vehicle_Owner o
    JOIN Vehicle v            ON v.owner_id = o.owner_id
    JOIN Traffic_Violation tv ON tv.plate_no = v.plate_no
    JOIN Fine_Challan fc      ON fc.violation_id = tv.violation_id
    WHERE o.owner_id = ? AND fc.status <> 'Paid'
  `,

  finesReport: 'CALL fines_report()',
  tollRevenue: 'CALL toll_revenue_report()',
  challanStatus: `
    SELECT status, COUNT(*) AS total_challans, SUM(total_amount) AS total_amount
    FROM Fine_Challan GROUP BY status
  `
};
