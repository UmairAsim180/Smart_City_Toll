module.exports = {
  // Check that the database connection works during startup.
  connectionCheck: 'SELECT 1',

  // ===== PAGE 1: INSERT / UPDATE / DELETE =====
  // Get all owners in owner ID order.
  getOwners: 'SELECT * FROM Vehicle_Owner ORDER BY owner_id',
  // Insert an owner using the submitted owner fields.
  insertOwner: 'INSERT INTO Vehicle_Owner (cnic, full_name, phone, email, address) VALUES (?, ?, ?, ?, ?)',
  // Update an owner's submitted fields by the owner ID from the URL.
  updateOwner: 'UPDATE Vehicle_Owner SET cnic = ?, full_name = ?, phone = ?, email = ?, address = ? WHERE owner_id = ?',
  // Delete an owner by the owner ID from the URL.
  deleteOwner: 'DELETE FROM Vehicle_Owner WHERE owner_id = ?',
  // Get all vehicles in plate number order.
  getVehicles: 'SELECT * FROM Vehicle ORDER BY plate_no',
  // Insert a vehicle using the submitted vehicle fields.
  insertVehicle: 'INSERT INTO Vehicle (plate_no, owner_id, make, model, color, registration_city) VALUES (?, ?, ?, ?, ?, ?)',
  // Update a vehicle by its URL plate number, without changing its plate number.
  updateVehicle: 'UPDATE Vehicle SET owner_id = ?, make = ?, model = ?, color = ?, registration_city = ? WHERE plate_no = ?',
  // Delete a vehicle by the plate number from the URL.
  deleteVehicle: 'DELETE FROM Vehicle WHERE plate_no = ?',

  // ===== PAGE 2: SEARCH (JOINs and SUBQUERIES) =====
  // Search a plate across owners, violations, violation types, and optional challans.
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
  // Find traffic violations that do not yet have a challan.
  unfinedViolations: `
    SELECT violation_id, plate_no, violation_code, \`timestamp\`
    FROM Traffic_Violation
    WHERE violation_id NOT IN (SELECT violation_id FROM Fine_Challan
                               WHERE violation_id IS NOT NULL)
  `,
  // Find unpaid and overdue challans belonging to one vehicle owner.
  ownerUnpaid: `
    SELECT o.owner_id, o.full_name, v.plate_no, fc.challan_id, fc.total_amount,
           fc.due_date, fc.status
    FROM Vehicle_Owner o
    JOIN Vehicle v            ON v.owner_id = o.owner_id
    JOIN Traffic_Violation tv ON tv.plate_no = v.plate_no
    JOIN Fine_Challan fc      ON fc.violation_id = tv.violation_id
    WHERE o.owner_id = ? AND fc.status <> 'Paid'
  `,

  // ===== PAGE 3: REPORTS =====
  // Run the stored procedure that reports fines per owner.
  finesReport: 'CALL fines_report()',
  // Run the stored procedure that reports toll revenue per plaza.
  tollRevenue: 'CALL toll_revenue_report()',
  // Count challans and sum their amounts for each status.
  challanStatus: `
    SELECT status, COUNT(*) AS total_challans, SUM(total_amount) AS total_amount
    FROM Fine_Challan GROUP BY status
  `
};
