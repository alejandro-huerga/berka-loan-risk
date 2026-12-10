SELECT
    l.loan_id,
    a.district_id AS account_district,
    c.district_id AS client_district
FROM loan AS l
JOIN account AS a ON a.account_id = l.account_id
LEFT JOIN disp   AS d ON d.account_id = l.account_id AND d.type = 'OWNER'
LEFT JOIN client AS c ON c.client_id  = d.client_id;