-- One row per loan: financial stress signals in the 90 days BEFORE the loan date
WITH win AS (
    SELECT l.loan_id, t.k_symbol, t.balance, t.amount
    FROM loan AS l
    JOIN trans AS t
        ON  t.account_id = l.account_id
        AND t.date <  l.date
        AND t.date >= date(l.date, '-90 days')
)
SELECT
    l.loan_id,
    SUM(CASE WHEN w.k_symbol = 'SANKC. UROK' THEN 1 ELSE 0 END)           AS n_penalty_interest,
    SUM(CASE WHEN w.balance < 0 THEN 1 ELSE 0 END)                        AS n_negative_balance,
    SUM(CASE WHEN w.k_symbol IN ('SIPO', 'POJISTNE') THEN w.amount ELSE 0 END) AS fixed_payments
FROM loan AS l
LEFT JOIN win AS w ON w.loan_id = l.loan_id
GROUP BY l.loan_id;