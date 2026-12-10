-- loan and trans

SELECT
    l.loan_id,
    l.account_id,
    l.date AS loan_date,
    COUNT(t.trans_id) AS number_transactions, 
    AVG(t.balance) AS avg_balance, 
    SUM(CASE WHEN t.type = 'PRIJEM' THEN t.amount ELSE 0 END) AS total_credits,
    SUM(CASE WHEN t.type != 'PRIJEM' THEN t.amount ELSE 0 END) AS total_debits

FROM loan AS l
LEFT JOIN trans AS t ON t.account_id = l.account_id
     AND t.date <  l.date
     AND t.date >= date(l.date, '-90 days')
GROUP BY l.loan_id, l.account_id, l.date;

-- 2 (si los cambios cuadran para determinar si son entradas o salidas)

WITH ordered AS (
    SELECT
        account_id, trans_id, type, amount, balance,
        LAG(balance) OVER (PARTITION BY account_id ORDER BY date, trans_id) AS prev_balance
    FROM trans
)
SELECT
    type,
    COUNT(*) AS n,
    SUM(CASE WHEN balance - prev_balance =  amount THEN 1 ELSE 0 END) AS matches_plus,
    SUM(CASE WHEN balance - prev_balance = -amount THEN 1 ELSE 0 END) AS matches_minus
FROM ordered
WHERE prev_balance IS NOT NULL
GROUP BY type;

-- 3: averiguar desajuste entre saldo e importes

WITH ordered AS (
    SELECT
        type, amount, balance, date,
        LAG(balance) OVER (PARTITION BY account_id ORDER BY date, trans_id) AS prev_balance,
        LAG(date)    OVER (PARTITION BY account_id ORDER BY date, trans_id) AS prev_date
    FROM trans
),
checked AS (
    SELECT
        type,
        (date = prev_date) AS same_day,
        (balance - prev_balance)
            - CASE WHEN type = 'PRIJEM' THEN amount ELSE -amount END AS gap
    FROM ordered
    WHERE prev_balance IS NOT NULL
)
SELECT
    type,
    same_day,
    COUNT(*) AS n,
    SUM(CASE WHEN gap = 0 THEN 1 ELSE 0 END) AS exact,
    SUM(CASE WHEN ABS(gap) > 0 AND ABS(gap) <= 1 THEN 1 ELSE 0 END) AS small,
    SUM(CASE WHEN ABS(gap) > 1 THEN 1 ELSE 0 END) AS large
FROM checked
GROUP BY type, same_day;

-- 4: 

SELECT account_id, date, COUNT(*) AS n
FROM trans
WHERE type = 'PRIJEM'
GROUP BY account_id, date
HAVING COUNT(*) >= 3
LIMIT 5;

SELECT trans_id, date, type, operation, k_symbol, amount, balance
FROM trans
WHERE account_id = 31
  AND date BETWEEN date('1998-02-28', '-1 day') AND date('1998-02-28', '+1 day')
ORDER BY date, trans_id;


-- 5:

SELECT
    k_symbol,
    COUNT(*)      AS n,
    MIN(trans_id) AS min_id,
    MAX(trans_id) AS max_id
FROM trans
GROUP BY k_symbol
ORDER BY min_id DESC;


-- 6:

WITH ordered AS (
    SELECT
        type, amount, balance,
        LAG(balance) OVER (
            PARTITION BY account_id
            ORDER BY date, trans_id
        ) AS prev_by_id,
        LAG(balance) OVER (
            PARTITION BY account_id
            ORDER BY date,
                     CASE WHEN k_symbol IN ('UROK', 'SANKC. UROK') THEN 0 ELSE 1 END,
                     trans_id
        ) AS prev_interest_first
    FROM trans
)
SELECT
    type,
    COUNT(*) AS n,
    AVG(balance - prev_by_id =
        CASE WHEN type = 'PRIJEM' THEN amount ELSE -amount END) AS share_exact_A,
    AVG(balance - prev_interest_first =
        CASE WHEN type = 'PRIJEM' THEN amount ELSE -amount END) AS share_exact_B
FROM ordered
WHERE prev_by_id IS NOT NULL
GROUP BY type;

-- 7: Cambiamos de ultimo movimiento en el dia para el saldo anterior al cierre

WITH daily AS (
    SELECT
        account_id,
        date,
        SUM(CASE WHEN type = 'PRIJEM' THEN amount ELSE -amount END) AS net_flow
    FROM trans
    GROUP BY account_id, date
),
eod AS (
    SELECT
        account_id,
        date,
        SUM(net_flow) OVER (PARTITION BY account_id ORDER BY date) AS eod_balance
    FROM daily
)
SELECT
    COUNT(*) AS n_days,
    COUNT(b.account_id) AS days_matching,
    1.0 * COUNT(b.account_id) / COUNT(*) AS share_matching
FROM eod AS e
LEFT JOIN (SELECT DISTINCT account_id, date, balance FROM trans) AS b
    ON  b.account_id = e.account_id
    AND b.date = e.date
    AND b.balance = e.eod_balance;

-- 8: mejorando la anterior

-- One row per loan, summarising the 90 days BEFORE the loan date.
-- Order-independent features are exact; last_balance is approximate (see decisions.md).
WITH win AS (
    SELECT
        l.loan_id, t.trans_id, t.date, t.type, t.amount, t.balance, t.k_symbol
    FROM loan AS l
    JOIN trans AS t
        ON  t.account_id = l.account_id
        AND t.date <  l.date
        AND t.date >= date(l.date, '-90 days')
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