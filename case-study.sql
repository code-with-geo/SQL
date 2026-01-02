USE hospital;

/* Patient Visit Summary with Assigned Doctor & Diagnosis */
SELECT 
    t.transaction_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    t.encounter_type,
    t.start_dt,
    t.end_dt,
    d.icd_code,
    d.description AS diagnosis_description
FROM TransactionTable t
JOIN Patient p ON p.patient_id = t.patient_id
JOIN Employee e ON e.employee_id = t.employee_id
LEFT JOIN Diagnosis d ON d.transaction_id = t.transaction_id AND d.is_primary = TRUE
ORDER BY t.start_dt DESC;

/* Billing & Payment Status */
SELECT 
    b.billing_id,
    t.transaction_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    b.amount AS total_amount,
    IFNULL(SUM(pay.amount), 0) AS total_paid,
    (b.amount - IFNULL(SUM(pay.amount), 0)) AS balance,
    b.status,
    b.created_at
FROM Billing b
JOIN TransactionTable t ON t.transaction_id = b.transaction_id
JOIN Patient p ON p.patient_id = t.patient_id
LEFT JOIN Payment pay ON pay.billing_id = b.billing_id
GROUP BY b.billing_id, p.first_name, p.last_name, t.transaction_id
ORDER BY b.created_at DESC;

/* Daily Hospital Activity */
SELECT 
    DATE(t.start_dt) AS visit_date,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    CONCAT(e.first_name, ' ', e.last_name) AS doctor_name,
    t.encounter_type,
    t.visit_reason,
    IFNULL(d.description, 'No Diagnosis') AS diagnosis,
    IFNULL(b.amount, 0) AS billed_amount
FROM TransactionTable t
JOIN Patient p ON p.patient_id = t.patient_id
JOIN Employee e ON e.employee_id = t.employee_id
LEFT JOIN Diagnosis d ON d.transaction_id = t.transaction_id AND d.is_primary = TRUE
LEFT JOIN Billing b ON b.transaction_id = t.transaction_id
WHERE DATE(t.start_dt) BETWEEN '2025-01-01' AND '2025-01-30' 
ORDER BY t.start_dt;


