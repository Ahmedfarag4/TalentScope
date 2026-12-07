# SQL Server analysis

Run in SSMS:
1. Schema/01_Create_Tables.sql (keeps existing tables).
2. Schema/02_Import_Data.sql (imports empty tables only; edit the local path if needed).
3. Schema/03_Validate_Data.sql (check every row count and orphan check).
4. Schema/04_Relationships.sql (adds five primary keys and ten foreign keys).
5. Queries/01 through 04.
6. Views/01_Dashboard_Views.sql.

The schema follows the original CSV headers and columns added by Python notebook 04. The counts are from notebook 07 saved on GitHub. The import assumes SQL Server 2017+ and UTF-8 CSV with LF line endings, quoted fields, and a SQL Server service account with read access. Existing tables are not overwritten; check their schema and counts, especially any imported by the wizard. If bulk import fails, report the exact error; do not drop existing data. For the wizard alternative, import into empty precreated tables using the Import Data wizard, not Import Flat File (which creates new tables). Do not run both import methods on the same populated table.

Salary comparisons use annualized USD base salary estimates, not all job listings. Skill labels are broad categories. Unknown remote status is not onsite. Daily trends describe this 2024 sample only. Multiple skills/industries per job mean category counts are not additive. Dashboard views keep the job grain separate from bridge tables.

Status: scripts prepared from source headers and reviewed statically; execution on the local SQL Server is pending. No SQL results are claimed.
