-- One row per loan, summarising the 180 days BEFORE the loan date.

-- Order-independent features are exact; last_balance is approximate (see decisions.md).
WITH win AS (
    SELECT
        l.loan_id, t.trans_id, t.date, t.type, t.amount, t.balance, t.k_symbol
    FROM loan AS l
    JOIN trans AS t
        ON  t.account_id = l.account_id
        AND t.date <  l.date
        AND t.date >= date(l.date, '-180 days')
),
ranked AS (
    SELECT
        loan_id, balance,
        ROW_NUMBER() OVER (
            PARTITION BY loan_id
            ORDER BY date DESC,
                     CASE WHEN k_symbol IN ('UROK', 'SANKC. UROK') THEN 0 ELSE 1 END DESC,
                     trans_id DESC
        ) AS rn,
        MIN(balance) OVER (PARTITION BY loan_id, date) AS day_min,
        MAX(balance) OVER (PARTITION BY loan_id, date) AS day_max
    FROM win
),
last_row AS (
    SELECT loan_id, balance AS last_balance, day_min, day_max
    FROM ranked
    WHERE rn = 1
)
SELECT
    l.loan_id,
    l.account_id,
    l.date AS loan_date,
    COUNT(w.trans_id) AS number_transactions,
    AVG(w.balance)    AS avg_balance,
    MIN(w.balance)    AS min_balance,
    MAX(w.balance)    AS max_balance,
    SUM(CASE WHEN w.type = 'PRIJEM' THEN w.amount ELSE 0 END)           AS total_credits,
    SUM(CASE WHEN w.type IN ('VYDAJ', 'VYBER') THEN w.amount ELSE 0 END) AS total_debits,
    MAX(r.last_balance) AS last_balance,
    MAX(r.day_min)      AS last_day_min_balance,
    MAX(r.day_max)      AS last_day_max_balance
FROM loan AS l
LEFT JOIN win      AS w ON w.loan_id = l.loan_id
LEFT JOIN last_row AS r ON r.loan_id = l.loan_id
GROUP BY l.loan_id, l.account_id, l.date;