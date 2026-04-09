# PlatinumRx Data Analyst Assignment

**Submitted by:** Surya  
**Assignment:** Data Analysis — SQL, Spreadsheets, Python

---

## Project Structure

```
PlatinumRx_Assignment/
│
├── SQL/
│   ├── 01_Hotel_Schema_Setup.sql    # Table creation + sample data for Hotel system
│   ├── 02_Hotel_Queries.sql         # Solutions for Part A (Questions 1–5)
│   ├── 03_Clinic_Schema_Setup.sql   # Table creation + sample data for Clinic system
│   └── 04_Clinic_Queries.sql        # Solutions for Part B (Questions 1–5)
│
├── Spreadsheets/
│   └── Ticket_Analysis.xlsx         # Workbook with ticket, feedbacks, outlet_analysis sheets
│
├── Python/
│   ├── 01_Time_Converter.py         # Converts minutes to human-readable format
│   └── 02_Remove_Duplicates.py      # Removes duplicate characters from a string
│
└── README.md
```

---

## Phase 1 — SQL Proficiency

### Tools Used
- MySQL Workbench (MySQL 8.0)

### How to Run
1. Open MySQL Workbench and connect to your local server.
2. Run `01_Hotel_Schema_Setup.sql` — creates tables and inserts sample data for the Hotel system.
3. Run `02_Hotel_Queries.sql` — executes all 5 Hotel queries.
4. Run `03_Clinic_Schema_Setup.sql` — creates tables and inserts sample data for the Clinic system.
5. Run `04_Clinic_Queries.sql` — executes all 5 Clinic queries.

> Each setup script uses `DROP TABLE IF EXISTS` at the top so it can be re-run cleanly without errors.

---

### Part A — Hotel Management System

#### Q1. Last booked room for every user
- Joined `users` and `bookings`.
- Used a correlated subquery with `MAX(booking_date)` per user to find their most recent booking.
- Returned `user_id` and the `room_no` from that latest booking.

#### Q2. Booking ID and total billing amount for November 2021
- Joined three tables: `bookings → booking_commercials → items`.
- Filtered `booking_date` to `YEAR = 2021` and `MONTH = 11`.
- Calculated total amount as `SUM(item_quantity * item_rate)` grouped by `booking_id`.

#### Q3. Bills in October 2021 with amount > 1000
- Joined `booking_commercials → items`.
- Filtered `bill_date` to October 2021.
- Grouped by `bill_id` and used `HAVING SUM(item_quantity * item_rate) > 1000`.

#### Q4. Most and least ordered item per month in 2021
- Used a CTE to compute total quantity per item per month.
- Applied `RANK()` window function — once ordered `DESC` (most) and once `ASC` (least) within each month partition.
- Selected rank = 1 from each to get both extremes per month.

#### Q5. Customer with the 2nd highest bill per month in 2021
- Used a CTE to calculate total bill per user per month (joining all 4 tables).
- Applied `DENSE_RANK()` window function ordered `DESC` by bill value within each month.
- Selected rank = 2 for the second highest.
- Used `DENSE_RANK` (not `RANK`) so that a tie at rank 1 does not skip rank 2.

---

### Part B — Clinic Management System

#### Q1. Revenue by sales channel for a given year
- Simple `GROUP BY sales_channel` with `SUM(amount)` on `clinic_sales`.
- Filtered by `YEAR(datetime) = 2021`.

#### Q2. Top 10 most valuable customers for a given year
- Joined `clinic_sales → customer`.
- Grouped by customer, summed their total spending.
- Ordered `DESC` and used `LIMIT 10`.

#### Q3. Month-wise revenue, expense, profit, and status
- Created two separate CTEs — one for monthly revenue (from `clinic_sales`), one for monthly expenses (from `expenses`).
- `LEFT JOIN` on month number so months with no expenses still appear with zero.
- `Profit = Revenue − Expense`.
- Used a `CASE` statement: `'Profitable'` if profit > 0, else `'Not Profitable'`.

#### Q4. Most profitable clinic per city for a given month
- Computed profit per clinic for the given month using `LEFT JOIN` between `clinics`, `clinic_sales`, and `expenses`.
- Applied `RANK() OVER (PARTITION BY city ORDER BY profit DESC)`.
- Selected rank = 1 — the most profitable clinic in each city.

#### Q5. Second least profitable clinic per state for a given month
- Same profit computation as Q4.
- Applied `DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC)` — ascending so rank 1 = least profitable.
- Selected rank = 2 for the second least profitable clinic per state.

---

## Phase 2 — Spreadsheet Proficiency

### Tools Used
- Microsoft Excel

### File
`Spreadsheets/Ticket_Analysis.xlsx` — contains 3 sheets.

---

### Sheet: `ticket`
Contains the raw ticket data with two helper columns added:

| Column | Formula | Purpose |
|--------|---------|---------|
| F — Same Day? | `=IF(INT(B2)=INT(C2),"Yes","No")` | Checks if created and closed date (ignoring time) are the same |
| G — Same Hour? | `=IF(AND(INT(B2)=INT(C2),HOUR(B2)=HOUR(C2)),"Yes","No")` | Checks if same date AND same hour |

`INT()` strips the time portion from a datetime, leaving only the date for comparison.

---

### Sheet: `feedbacks`

#### Q1 — Populate `ticket_created_at`
- The `cms_id` column is the common key between `feedbacks` and `ticket` sheets.
- Used `INDEX-MATCH` in column D:

```excel
=INDEX(ticket!$B:$B, MATCH(A2, ticket!$E:$E, 0))
```

- `MATCH` finds the row in the ticket sheet where `cms_id` matches.
- `INDEX` returns the `created_at` value from that row.
- `INDEX-MATCH` is preferred over `VLOOKUP` here because the lookup column (`cms_id`) is to the right of the return column (`created_at`) in the ticket sheet.

---

### Sheet: `outlet_analysis`

#### Q2a — Tickets created and closed on the same day (per outlet)

```excel
=COUNTIFS(ticket!$D:$D, A2, ticket!$F:$F, "Yes")
```

#### Q2b — Tickets created and closed in the same hour of the same day (per outlet)

```excel
=COUNTIFS(ticket!$D:$D, A2, ticket!$G:$G, "Yes")
```

- `ticket!$D:$D` is the `outlet_id` column — used to filter per outlet.
- `ticket!$F:$F` and `ticket!$G:$G` are the helper columns from the ticket sheet.

---

## Phase 3 — Python Proficiency

### Tools Used
- Python 3.x

### How to Run
```bash
python Python/01_Time_Converter.py
python Python/02_Remove_Duplicates.py
```

---

### Q1 — Time Converter (`01_Time_Converter.py`)

**Logic:**
- `hours = total_minutes // 60` — integer division gives full hours.
- `remaining_minutes = total_minutes % 60` — modulo gives leftover minutes.
- Output formatted as `"X hrs Y minutes"`.

**Edge cases handled:**
- `0` minutes → `"0 minutes"`
- Exact hours with no remainder → `"2 hrs"`
- Less than 60 minutes → `"45 minutes"`

**Sample Output:**
```
  130 minutes  →  2 hrs 10 minutes
  110 minutes  →  1 hrs 50 minutes
   60 minutes  →  1 hrs
   45 minutes  →  45 minutes
```

---

### Q2 — Remove Duplicates (`02_Remove_Duplicates.py`)

**Logic:**
- Start with an empty string `result = ""`.
- Loop through each character in the input string using a `for` loop.
- If the character is not already in `result`, append it.
- If it already exists, skip it.
- Preserves the original order of first appearance.

**No external imports or built-in `set()` used — only a plain loop as required.**

**Sample Output:**
```
Input:  "programming"
Output: "progamin"

Input:  "mississippi"
Output: "misp"
```

---

## Assumptions

- SQL queries are written for **MySQL 8.0**. Window functions (`RANK`, `DENSE_RANK`, `ROW_NUMBER`) require MySQL 8+ or PostgreSQL.
- For Clinic Q4 and Q5, the month is set to `3` (March) as a sample. It can be changed to any month by updating the value in the query.
- Sample data added to all tables is representative and sufficient to validate all query logic.
- In the ticket sheet, the second row (`qer-fal-092`) has no `cms_id` — this matches the original assignment data. The `INDEX-MATCH` will only populate rows that have a valid `cms_id`.
