# Smart City Toll

## Run the application

1. Install Node.js and MySQL. MySQL Workbench can be used to manage the database.
2. In Workbench, run `database/schema.sql`, then `database/seed.sql`. Run `database/procedures.sql` once it exists.
3. In `backend/`, copy `.env.example` to `.env` and enter your MySQL password.
4. In a terminal, change to `backend/`, then run:

   ```text
   npm install
   npm start
   ```

5. Open [http://localhost:3000](http://localhost:3000) in a browser.
6. Confirm the terminal prints `Connected to MySQL: toll_system`.

## Troubleshooting

- `ER_ACCESS_DENIED_ERROR`: Check the username and password in `backend/.env`.
- `ER_BAD_DB_ERROR`: Run `database/schema.sql` in MySQL Workbench to create the database.
- `ECONNREFUSED`: Start the MySQL service and confirm it is listening on the configured host.
- CORS or failed API requests: Start the backend and open `http://localhost:3000`; do not open the HTML files directly or use a separate Live Server port.
- A missing stored procedure error means `database/procedures.sql` has not been run or those procedures have not yet been added.
