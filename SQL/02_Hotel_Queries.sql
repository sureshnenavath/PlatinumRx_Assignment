-- ============================================================
-- 02_Hotel_Queries.sql
-- Hotel Management System - Part A (Questions 1-5)
-- ============================================================

-- ============================================================
-- Q1. For every user in the system, get the user_id and
--     last booked room_no
-- ============================================================
-- Logic: Join users → bookings, use MAX(booking_date) per user
--        to find the latest booking, then pick room_no from it.
-- ============================================================
SELECT
    u.user_id,
    b.room_no AS last_booked_room
FROM users u
JOIN bookings b
    ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);

-- Alternative using ROW_NUMBER (MySQL 8+ / PostgreSQL):
/*
SELECT user_id, room_no AS last_booked_room
FROM (
    SELECT
        user_id,
        room_no,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) AS rn
    FROM bookings
) ranked
WHERE rn = 1;
*/


-- ============================================================
-- Q2. Get booking_id and total billing amount of every booking
--     created in November, 2021
-- ============================================================
-- Logic: Join bookings → booking_commercials → items.
--        Total amount = SUM(item_quantity * item_rate).
--        Filter booking_date to November 2021.
-- ============================================================
SELECT
    bk.booking_id,
    SUM(bc.item_quantity * itm.item_rate) AS total_billing_amount
FROM bookings bk
JOIN booking_commercials bc
    ON bk.booking_id = bc.booking_id
JOIN items itm
    ON bc.item_id = itm.item_id
WHERE YEAR(bk.booking_date)  = 2021
  AND MONTH(bk.booking_date) = 11
GROUP BY bk.booking_id;


-- ============================================================
-- Q3. Get bill_id and bill amount of all bills raised in
--     October, 2021 having bill amount > 1000
-- ============================================================
-- Logic: Join booking_commercials → items.
--        Group by bill_id and sum up quantity * rate.
--        Use HAVING to filter bills where total > 1000.
-- ============================================================
SELECT
    bc.bill_id,
    SUM(bc.item_quantity * itm.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items itm
    ON bc.item_id = itm.item_id
WHERE YEAR(bc.bill_date)  = 2021
  AND MONTH(bc.bill_date) = 10
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * itm.item_rate) > 1000;


-- ============================================================
-- Q4. Determine the most ordered and least ordered item
--     of each month of year 2021
-- ============================================================
-- Logic: 
--   Step 1 – Compute total quantity ordered per item per month.
--   Step 2 – Use RANK() to rank items within each month by 
--             quantity (desc for most, asc for least).
--   Step 3 – Select the top-ranked (most) and bottom-ranked 
--             (least) items per month.
-- ============================================================
WITH monthly_item_qty AS (
    SELECT
        MONTH(bc.bill_date)     AS month_num,
        MONTHNAME(bc.bill_date) AS month_name,
        itm.item_name,
        SUM(bc.item_quantity)   AS total_qty
    FROM booking_commercials bc
    JOIN items itm ON bc.item_id = itm.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY
        MONTH(bc.bill_date),
        MONTHNAME(bc.bill_date),
        itm.item_name
),
ranked AS (
    SELECT
        month_num,
        month_name,
        item_name,
        total_qty,
        RANK() OVER (PARTITION BY month_num ORDER BY total_qty DESC) AS rank_desc,
        RANK() OVER (PARTITION BY month_num ORDER BY total_qty ASC)  AS rank_asc
    FROM monthly_item_qty
)
SELECT
    month_name,
    MAX(CASE WHEN rank_desc = 1 THEN item_name END) AS most_ordered_item,
    MAX(CASE WHEN rank_asc  = 1 THEN item_name END) AS least_ordered_item
FROM ranked
GROUP BY month_num, month_name
ORDER BY month_num;


-- ============================================================
-- Q5. Find the customers with the second highest bill value
--     of each month of year 2021
-- ============================================================
-- Logic:
--   Step 1 – Compute total bill value per user per month.
--   Step 2 – Use DENSE_RANK() within each month (desc order).
--   Step 3 – Select rows where rank = 2 (2nd highest bill).
-- Using DENSE_RANK so that if two users share 1st place,
-- the 2nd distinct value is still labelled rank 2.
-- ============================================================
WITH user_monthly_bill AS (
    SELECT
        MONTH(bc.bill_date)     AS month_num,
        MONTHNAME(bc.bill_date) AS month_name,
        bk.user_id,
        u.name                  AS customer_name,
        SUM(bc.item_quantity * itm.item_rate) AS total_bill
    FROM booking_commercials bc
    JOIN bookings bk  ON bc.booking_id = bk.booking_id
    JOIN users    u   ON bk.user_id    = u.user_id
    JOIN items    itm ON bc.item_id    = itm.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY
        MONTH(bc.bill_date),
        MONTHNAME(bc.bill_date),
        bk.user_id,
        u.name
),
ranked AS (
    SELECT
        month_num,
        month_name,
        user_id,
        customer_name,
        total_bill,
        DENSE_RANK() OVER (PARTITION BY month_num ORDER BY total_bill DESC) AS bill_rank
    FROM user_monthly_bill
)
SELECT
    month_name,
    user_id,
    customer_name,
    total_bill
FROM ranked
WHERE bill_rank = 2
ORDER BY month_num;
