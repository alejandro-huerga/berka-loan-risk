-- One row per loan: age and gender of the account owner at loan date
SELECT
    l.loan_id,
    c.gender,
    (julianday(l.date) - julianday(c.birth_date)) / 365.25 AS age_at_loan
FROM loan AS l
LEFT JOIN disp   AS d ON d.account_id = l.account_id AND d.type = 'OWNER'
LEFT JOIN client AS c ON c.client_id  = d.client_id;