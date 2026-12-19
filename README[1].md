# Retail Banking Transaction Analysis — PostgreSQL Project

## What is included
- `01_create_schema.sql` — PostgreSQL tables, primary/foreign keys, validation constraints and indexes.
- `02_analysis_queries.sql` — Sprint 1.4 logical ERD answers, Sprint 3 queries (11–20), Sprint 4 objective-based analysis, and row-count validation.
- `Retail_Banking_Project_Report.docx` — formatted project report and run guide.

## Database setup
1. In pgAdmin, connect to your PostgreSQL server.
2. Right-click **Databases → Create → Database** and name it `retail_banking_db`.
3. Open Query Tool on `retail_banking_db`.
4. Run `01_create_schema.sql`.
5. Import the CSVs into their matching tables using pgAdmin Import/Export Data. Import in this order:
   `branches`, `customers`, `accounts`, `loans`, `loan_payments`, `cards`, `transactions`.
   (Foreign-key dependencies require branches/customers before accounts/loans; accounts before cards/transactions.)
6. In Import/Export, choose **Import**, format **CSV**, enable **Header**, delimiter comma, and ensure the column order matches the table.
7. Run the validation query at the end of `02_analysis_queries.sql`. Expected row counts are listed there and in the brief.

## Important notes
- The brief provides a database ER diagram and expected row counts, but the uploaded PDF does not contain the CSV data files. Therefore this package includes executable SQL, not fabricated output values or data-derived findings.
- Verify CSV headers against the ER diagram and your actual files before importing. If the dataset uses different column names or formats, adjust the relevant table/CSV mapping.
- For time-based analysis, the project brief says use `MAX(transaction_date)` as the project's "today".
- Run each query separately in pgAdmin (highlight query → Execute) or run the entire script.
- Record actual results in the report's findings section after running the queries on the CSVs.
