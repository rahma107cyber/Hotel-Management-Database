# Hotel Management Database

A beginner-friendly Microsoft SQL Server database project for practicing relational database design and SQL queries.

## Contents
- `HotelManagementDB.sql` — creates the database, tables, relationships, sample records, and example queries.
- `README.md` — project overview and setup instructions.

## Tables
- **Hotels** — hotel details and city.
- **Rooms** — room number, type, nightly price, and room status.
- **Guests** — guest contact details.
- **Reservations** — guest bookings and check-in/check-out dates.
- **Payments** — payment amount, method, and status.

## Main SQL concepts
Primary keys, foreign keys, identity columns, NOT NULL, UNIQUE, CHECK constraints, INSERT, SELECT, JOIN, GROUP BY, aggregate functions, and CASE.

## How to run
1. Open SQL Server Management Studio (SSMS).
2. Connect to your SQL Server instance.
3. Open `HotelManagementDB.sql`.
4. Execute the script.
5. Refresh **Databases** and look for `HotelManagementDB`.

## Notes
All names and contact details are fictional sample data. This is an educational database project, not a production hotel booking or payment system. The sample script does not implement room-availability conflict checking or real payment processing.
