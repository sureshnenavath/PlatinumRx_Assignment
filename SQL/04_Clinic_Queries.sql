-- ============================================================
-- 04_Clinic_Queries.sql
-- Clinic Management System - Part B (Questions 1-5)
-- ============================================================

-- Set the target year variable (change value as needed)
-- In MySQL you can use a variable; in PostgreSQL use a CTE.
-- Replace 2021 with any year you need.

-- ============================================================
-- Q1. Find the revenue from each sales channel in a given year
-- ============================================================
-- Logic: Simple GROUP BY sales_channel with SUM(amount).
--        Filter by the desired year.
-- ============================================================
SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel
ORDER BY total_revenue DESC;


-- ============================================================
-- Q2. Find top 10 most valuable customers for a given year
-- ============================================================
-- Logic: Group by customer, sum their purchases for the year.
--        Order descending and limit to 10.
-- ============================================================
SELECT
    cs.uid,
    c.name          AS customer_name,
    c.mobile,
    SUM(cs.amount)  AS total_spent
FROM clinic_sales cs
JOIN customer c ON cs.uid = c.uid
WHERE YEAR(cs.datetime) = 2021
GROUP BY cs.uid, c.name, c.mobile
ORDER BY total_spent DESC
LIMIT 10;


-- ============================================================
-- Q3. Month-wise revenue, expense, profit, and status
--     (profitable / not-profitable) for a given year
-- ============================================================
-- Logic:
--   - Aggregate revenue per month from clinic_sales.
--   - Aggregate expenses per month from expenses table.
--   - LEFT JOIN so months with no expense still appear.
--   - Profit = Revenue - Expense.
--   - Status = 'Profitable' if profit > 0, else 'Not Profitable'.
-- ============================================================
WITH monthly_revenue AS (
    SELECT
        MONTH(datetime)     AS month_num,
        MONTHNAME(datetime) AS month_name,
        SUM(amount)         AS total_revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime), MONTHNAME(datetime)
),
monthly_expense AS (
    SELECT
        MONTH(datetime)     AS month_num,
        SUM(amount)         AS total_expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY MONTH(datetime)
)
SELECT
    mr.month_name,
    mr.total_revenue,
    COALESCE(me.total_expense, 0)                              AS total_expense,
    (mr.total_revenue - COALESCE(me.total_expense, 0))         AS profit,
    CASE
        WHEN (mr.total_revenue - COALESCE(me.total_expense, 0)) > 0
        THEN 'Profitable'
        ELSE 'Not Profitable'
    END AS status
FROM monthly_revenue mr
LEFT JOIN monthly_expense me ON mr.month_num = me.month_num
ORDER BY mr.month_num;


-- ============================================================
-- Q4. For each city find the most profitable clinic
--     for a given month
-- ============================================================
-- Logic:
--   - Compute profit per clinic for the given month.
--   - Use RANK() to rank clinics within each city by profit.
--   - Select rank = 1 (most profitable per city).
-- ============================================================
WITH clinic_profit AS (
    SELECT
        cl.cid,
        cl.clinic_name,
        cl.city,
        COALESCE(SUM(cs.amount), 0)                                  AS revenue,
        COALESCE(SUM(ex.amount), 0)                                  AS expense,
        COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(ex.amount), 0)   AS profit
    FROM clinics cl
    LEFT JOIN clinic_sales cs
        ON cl.cid = cs.cid
        AND YEAR(cs.datetime)  = 2021
        AND MONTH(cs.datetime) = 3    -- << change month here (1-12)
    LEFT JOIN expenses ex
        ON cl.cid = ex.cid
        AND YEAR(ex.datetime)  = 2021
        AND MONTH(ex.datetime) = 3    -- << same month
    GROUP BY cl.cid, cl.clinic_name, cl.city
),
ranked AS (
    SELECT
        city,
        clinic_name,
        profit,
        RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS rnk
    FROM clinic_profit
)
SELECT city, clinic_name, profit AS highest_profit
FROM ranked
WHERE rnk = 1
ORDER BY city;


-- ============================================================
-- Q5. For each state find the second least profitable clinic
--     for a given month
-- ============================================================
-- Logic:
--   - Same profit computation as Q4, but partition by state.
--   - Use DENSE_RANK() ordered ASC (lowest profit = rank 1).
--   - Select rank = 2 → second least profitable.
-- ============================================================
WITH clinic_profit AS (
    SELECT
        cl.cid,
        cl.clinic_name,
        cl.state,
        COALESCE(SUM(cs.amount), 0)                                  AS revenue,
        COALESCE(SUM(ex.amount), 0)                                  AS expense,
        COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(ex.amount), 0)   AS profit
    FROM clinics cl
    LEFT JOIN clinic_sales cs
        ON cl.cid = cs.cid
        AND YEAR(cs.datetime)  = 2021
        AND MONTH(cs.datetime) = 3    -- << change month here
    LEFT JOIN expenses ex
        ON cl.cid = ex.cid
        AND YEAR(ex.datetime)  = 2021
        AND MONTH(ex.datetime) = 3    -- << same month
    GROUP BY cl.cid, cl.clinic_name, cl.state
),
ranked AS (
    SELECT
        state,
        clinic_name,
        profit,
        DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS rnk
    FROM clinic_profit
)
SELECT state, clinic_name, profit AS second_least_profit
FROM ranked
WHERE rnk = 2
ORDER BY state;
