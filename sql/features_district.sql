-- One row per loan: economic context of the owner's district (client residence)
SELECT
    l.loan_id,
    dist.A3  AS region,
    dist.A4  AS district_inhabitants,
    dist.A10 AS urban_ratio,
    dist.A11 AS avg_salary,
    dist.A13 AS unemployment_96,
    dist.A14 AS entrepreneurs_per_1000,
    1000.0 * dist.A16 / dist.A4 AS crimes_per_1000_96
FROM loan AS l
LEFT JOIN disp     AS d    ON d.account_id = l.account_id AND d.type = 'OWNER'
LEFT JOIN client   AS c    ON c.client_id  = d.client_id
LEFT JOIN district AS dist ON dist.district_id = c.district_id;