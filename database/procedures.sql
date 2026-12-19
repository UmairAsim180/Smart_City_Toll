
USE toll_system;

DROP PROCEDURE IF EXISTS fines_report;
DROP PROCEDURE IF EXISTS toll_revenue_report;

DELIMITER //

CREATE PROCEDURE fines_report()
BEGIN
    SELECT o.owner_id,
           o.full_name,
           COUNT(c.challan_id)                                   AS total_challans,
           COALESCE(SUM(c.total_amount), 0)                      AS total_fines,
           COALESCE(SUM(CASE WHEN c.status <> 'Paid'
                             THEN c.total_amount END), 0)        AS unpaid_amount
    FROM Vehicle_Owner o
    LEFT JOIN Vehicle v ON v.owner_id = o.owner_id
    LEFT JOIN (
        SELECT tv.plate_no, fc.challan_id, fc.total_amount, fc.status
        FROM Fine_Challan fc
        JOIN Traffic_Violation tv ON tv.violation_id = fc.violation_id
        UNION ALL
        SELECT tg.plate_no, fc.challan_id, fc.total_amount, fc.status
        FROM Fine_Challan fc
        JOIN Toll_Transaction tt ON tt.transaction_id = fc.transaction_id
        JOIN RFID_Tag tg         ON tg.tag_id = tt.tag_id
    ) c ON c.plate_no = v.plate_no
    GROUP BY o.owner_id, o.full_name
    ORDER BY total_fines DESC;
END //

CREATE PROCEDURE toll_revenue_report()
BEGIN
    SELECT p.plaza_id,
           p.name                              AS plaza_name,
           COUNT(tt.transaction_id)            AS successful_crossings,
           COALESCE(SUM(tt.amount_deducted),0) AS total_revenue
    FROM Toll_Plaza p
    LEFT JOIN Toll_Lane l ON l.plaza_id = p.plaza_id
    LEFT JOIN Toll_Transaction tt ON tt.lane_id = l.lane_id
                                 AND tt.status = 'Success'
    GROUP BY p.plaza_id, p.name
    ORDER BY total_revenue DESC;
END //

DELIMITER ;
