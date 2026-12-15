# FRONTEND + BACKEND BUILD INSTRUCTIONS
**Project:** Smart City Toll & Traffic Enforcement (MySQL database project)
**For:** the group member building the frontend (with AI help)

> **How to use this file:** open the project folder in Antigravity and give the AI this exact message:
> *"Read FRONTEND_INSTRUCTIONS.md and database/schema.sql completely. Build exactly what is described, following every rule. Do not add anything extra. Do not change any file inside the database/ folder."*

---

## 0. THE GOAL (read this first)

This is a **database project**. The teacher grades DB concepts (constraints, normalization, joins, subqueries, procedures). The frontend only **demonstrates** the database. So:

- Keep it **small and simple**: exactly 3 pages.
- Every page must make a database concept **visible** (an error message from MySQL, a JOIN result, a calculated report).
- The code must be **easy for 5 students to read and explain**. Simple beats fancy.

---

## 1. NON-NEGOTIABLE RULES

1. **Database name is `toll_system`.** Tables and columns are defined ONLY in `database/schema.sql`. Use those exact names. **Never invent a table or column.** If something seems missing, leave it out and tell the user.
2. **Do NOT modify `database/schema.sql` or `database/seed.sql`.**
3. **Plain raw SQL only. No ORM** (no Sequelize, Prisma, Mongoose, TypeORM).
4. **All SQL lives in ONE file: `backend/queries.js`.** No SQL strings anywhere else. Every query has a one-line comment above it explaining what it does in plain English.
5. **Always use `?` placeholders** for user input (never build SQL by joining strings with user input).
6. **Show real MySQL errors on screen.** When a query fails (FK, CHECK, UNIQUE, NOT NULL), return MySQL's message to the page and display it in a red box. This is the main demo of constraints. **Do not hide, rewrite or "friendly-fy" these errors.**
7. **Calculations happen in MySQL** (SUM, COUNT, GROUP BY, stored procedures), **not in JavaScript.**
8. **No frameworks on the frontend: plain HTML + CSS + vanilla JavaScript** (`fetch`). No React, no Tailwind build step, no TypeScript.
9. **Beginner-readable code with comments.** No clever one-liners, no heavy abstractions.
10. **No login/authentication.** The System_User table exists only in the database.

---

## 2. TECH STACK (fixed)

| Part | Technology |
|---|---|
| Database | MySQL 8 (already running in MySQL Workbench) |
| Backend | Node.js + Express |
| DB driver | `mysql2` (promise version) |
| Config | `dotenv` |
| Frontend | HTML + CSS + vanilla JS, served by Express itself |

**Express serves the frontend folder as static files.** This means ONE command starts everything and there are no CORS problems.

---

## 3. FOLDER STRUCTURE (create exactly this)

```
Smart city toll/
├── database/
│   ├── schema.sql          (already exists, DO NOT EDIT)
│   ├── seed.sql            (already exists, DO NOT EDIT)
│   └── procedures.sql      (will be added by the team later)
├── backend/
│   ├── server.js           (Express app, routes)
│   ├── db.js               (MySQL connection pool)
│   ├── queries.js          (ALL SQL lives here)
│   ├── package.json
│   ├── .env                (real password, NEVER commit)
│   └── .env.example        (template, committed)
├── frontend/
│   ├── index.html          (home page with links to the 3 pages)
│   ├── manage.html         (Page 1)
│   ├── search.html         (Page 2)
│   ├── report.html         (Page 3)
│   ├── css/style.css
│   └── js/
│       ├── manage.js
│       ├── search.js
│       └── report.js
├── .gitignore
└── README.md
```

---

## 4. DATABASE CONNECTION (exact setup)

**`backend/.env.example`** (commit this):
```
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password_here
DB_NAME=toll_system
PORT=3000
```

Each member copies it to `.env` and writes their own MySQL password.

**`backend/db.js`:**
```js
require('dotenv').config();
const mysql = require('mysql2/promise');

// One shared pool of connections to MySQL
const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 5,
  dateStrings: true          // return DATE/DATETIME as plain text, avoids timezone confusion
});

module.exports = pool;
```

**On startup, `server.js` must run `SELECT 1` once** and print `Connected to MySQL: toll_system` on success, or print the real error and exit. This tells the team instantly whether the connection works.

**`backend/package.json` dependencies:** `express`, `mysql2`, `dotenv` only. Start script: `"start": "node server.js"`.

---

## 5. BACKEND RULES

- `server.js` does: load `express.json()`, serve `../frontend` with `express.static`, define API routes, start on `PORT`.
- Every route is `async` with `try/catch`.
- **On error, respond with HTTP 400 and JSON:** `{ "error": err.sqlMessage || err.message, "code": err.code }`
- **On success:** `{ "message": "...", "data": ... }` or the rows array.
- Routes only call functions/strings from `queries.js`. They contain no SQL themselves.

### API routes to build

| Method | Route | Purpose | Page |
|---|---|---|---|
| GET | `/api/owners` | list all owners | 1 |
| POST | `/api/owners` | insert owner | 1 |
| PUT | `/api/owners/:id` | update owner | 1 |
| DELETE | `/api/owners/:id` | delete owner | 1 |
| GET | `/api/vehicles` | list all vehicles | 1 |
| POST | `/api/vehicles` | insert vehicle | 1 |
| PUT | `/api/vehicles/:plate` | update vehicle | 1 |
| DELETE | `/api/vehicles/:plate` | delete vehicle | 1 |
| GET | `/api/search/plate/:plate` | JOIN search by plate | 2 |
| GET | `/api/search/unfined-violations` | subquery: violations with no challan | 2 |
| GET | `/api/search/owner-unpaid/:ownerId` | all unpaid challans for an owner | 2 |
| GET | `/api/report/fines-per-owner` | calls procedure `fines_report` | 3 |
| GET | `/api/report/toll-revenue` | calls procedure `toll_revenue_report` | 3 |
| GET | `/api/report/challan-status` | count and total per challan status | 3 |

---

## 6. `backend/queries.js` (structure)

Export an object. Each entry is a SQL string with a one-line comment. Sections:

```js
module.exports = {
  // ===== PAGE 1: INSERT / UPDATE / DELETE =====
  // (owners and vehicles: plain INSERT, UPDATE, DELETE, SELECT *)

  // ===== PAGE 2: SEARCH (JOINs and SUBQUERIES) =====
  // searchByPlate: JOIN Vehicle, Vehicle_Owner, Traffic_Violation,
  //                Violation_Type, LEFT JOIN Fine_Challan (at least 4 tables)
  // unfinedViolations: SELECT ... FROM Traffic_Violation
  //                    WHERE violation_id NOT IN (SELECT violation_id FROM Fine_Challan
  //                    WHERE violation_id IS NOT NULL)
  // ownerUnpaid: JOIN Vehicle_Owner, Vehicle, Traffic_Violation, Fine_Challan
  //              WHERE fc.status <> 'Paid'

  // ===== PAGE 3: REPORTS =====
  // finesReport:      'CALL fines_report()'
  // tollRevenue:      'CALL toll_revenue_report()'
  // challanStatus:    SELECT status, COUNT(*), SUM(total_amount) FROM Fine_Challan GROUP BY status
};
```

> **Important:** the team members will later replace or add their own queries in this file. The AI must keep this file clean, sectioned and commented so that is easy. Mark every placeholder query with `// TEAM: replace with member's own query if needed`.

> `fines_report` and `toll_revenue_report` are stored procedures that the team will write in `database/procedures.sql`. Until they exist, those two report buttons will show a MySQL error ("PROCEDURE does not exist"). **That is expected. Do not recreate the procedures in JavaScript.**

---

## 7. THE 3 PAGES

All pages share the same simple layout: a top navigation bar (Home, Manage, Search, Report), a heading, and a content area. Clean and minimal CSS: neutral colors, readable fonts, tables with borders. **No animations, no libraries.**

### Home (`index.html`)
Project title, one-line description, and 3 big buttons linking to the pages.

### Page 1: Manage Data (`manage.html`): INSERT / UPDATE / DELETE
Demonstrates: **PK, FK, NOT NULL, UNIQUE, CHECK constraints.**

- Two sections: **Vehicle Owners** and **Vehicles**.
- Each section has a form (all fields of that table from `schema.sql`) and **three buttons: Insert, Update, Delete.**
- Below each form, a table that shows the current rows (refreshes after every action).
- Clicking a row in the table fills the form (so Update/Delete are easy).
- A **message box** at the top of each section:
  - Green on success.
  - **Red on failure, showing the exact MySQL error message** (e.g. `Cannot add or update a child row: a foreign key constraint fails`).
- Do **not** add any frontend validation that blocks bad data. The point is to let MySQL reject it and show the error.

### Page 2: Search (`search.html`): SELECT across multiple tables
Demonstrates: **JOINs and subqueries.**

- A text box + **Search** button: search by plate number. Results table shows owner name, vehicle, violation description, fine amount, challan status (JOIN across 4+ tables). Vehicles with no challan must still appear (LEFT JOIN).
- A button **"Show violations not yet fined"**: runs the subquery.
- A box for owner ID + button **"Show unpaid challans"**.
- Results appear in a plain table. If no rows, show "No results found".
- Above every result table, show a small grey line with **which query ran** (its comment text), so the team can explain it in the viva.

### Page 3: Report (`report.html`): calculation on the backend
Demonstrates: **aggregates, GROUP BY, stored procedures.**

- Three buttons: **Fines per owner**, **Toll revenue per plaza**, **Challans by status**.
- Each button calls its API route and shows the result table.
- **All calculation is done in SQL.** JavaScript only displays the rows.
- Show a note under each button: `Calculated by: stored procedure fines_report` (or the query name).

---

## 8. FRONTEND CODE RULES

- One JS file per page. Use `fetch` with `async/await`.
- A tiny helper that turns any array of row objects into an HTML table (column names from the object keys). Reuse it on all pages (put it in `js/` as `table.js`, loaded by each page).
- Escape text before inserting into HTML (avoid HTML injection).
- No `localStorage`, no cookies, no external CDN scripts, no icon libraries.

---

## 9. RUN INSTRUCTIONS (must be written in `README.md`)

1. Install Node.js and MySQL (MySQL Workbench is fine).
2. In Workbench, run `database/schema.sql`, then `database/seed.sql`. Then run `database/procedures.sql` once it exists.
3. In `backend/`: copy `.env.example` to `.env` and fill in the MySQL password.
4. In `backend/`: `npm install`, then `npm start`.
5. Open `http://localhost:3000` in the browser.
6. Terminal must print `Connected to MySQL: toll_system`.

**Troubleshooting section in the README:**
- `ER_ACCESS_DENIED_ERROR`: wrong password in `.env`.
- `ER_BAD_DB_ERROR`: `schema.sql` was not run.
- `ECONNREFUSED`: MySQL service is not running.

---

## 10. ACCEPTANCE TESTS (the work is only done if ALL of these pass)

| # | Test | Expected result |
|---|---|---|
| 1 | `npm start` | prints `Connected to MySQL: toll_system` |
| 2 | Page 1: insert vehicle with `owner_id = 999` | red box with FK error |
| 3 | Page 1: insert owner with CNIC `123` | red box with CHECK error |
| 4 | Page 1: delete owner 1 (has vehicles) | red box with FK error |
| 5 | Page 1: insert a valid new owner | green box, appears in the table |
| 6 | Page 2: search `LEA-1234` | owner Ahmed Raza + his violation + challan status |
| 7 | Page 2: "violations not yet fined" | violations 5, 6 and 8 |
| 8 | Page 3: "Challans by status" | rows for Paid, Unpaid, Overdue with counts and totals |
| 9 | Search for a plate with no violations | "No results found", no crash |
| 10 | `grep` for `SELECT`/`INSERT` outside `queries.js` | nothing found |

---

## 11. WHAT THE AI MUST NOT DO

- Do not create an ORM, models, migrations or a second database.
- Do not generate fake data in JavaScript. Data comes from MySQL only.
- Do not add extra pages, extra tables, login, charts or dashboards.
- Do not rename tables or columns.
- Do not commit `.env`.
- Do not hide MySQL errors.
- Do not write long files without comments. Every function gets a one-line comment.

---

## 12. FINAL OUTPUT CHECKLIST (AI must confirm at the end)

- [ ] Folder structure matches section 3
- [ ] All SQL is inside `backend/queries.js` only
- [ ] `.env` is in `.gitignore`; `.env.example` exists
- [ ] All 3 pages built and linked from the home page
- [ ] MySQL errors are shown in red on Page 1
- [ ] README has run steps and troubleshooting
- [ ] A short list of "what each file does" is printed so the group can study it
